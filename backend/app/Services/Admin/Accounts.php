<?php

namespace App\Services\Admin;

use App\Enums\AccountStatus;
use App\Enums\EmailCodePurpose;
use App\Enums\Role;
use App\Models\Merchant;
use App\Models\User;
use App\Notifications\InviteNotification;
use App\Services\EmailCodes;
use App\Support\Email;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Str;

/**
 * Every admin write on accounts goes through here (the panel, make-admin): the rules, the invite mail and the
 * audit entry share one DB transaction. Rule violations throw AccountRuleException.
 */
class Accounts
{
    /** The shop's `unlisted_reason` while its partner is deactivated; the Shops screen tells this apart from an admin's own reason. */
    public const DEACTIVATED_REASON = 'Partner account deactivated';

    public function __construct(private readonly Audit $audit, private readonly EmailCodes $codes) {}

    /**
     * New admin or partner (with its shop) in Invited state; sends the invite.
     *
     * @param  array{name: string, email: string, is_super_admin?: bool}  $account
     * @param  array<string, mixed>|null  $shop  merchant columns, partners only
     */
    public function create(Role $role, array $account, ?array $shop = null): User
    {
        return DB::transaction(function () use ($role, $account, $shop): User {
            $user = new User(['name' => $account['name'], 'email' => Email::normalise($account['email'])]);
            // `role` and the flag are not mass-assignable. Nobody knows the random password; the invite link sets the real one.
            $user->forceFill([
                'role' => $role,
                'is_super_admin' => $role === Role::Admin && ($account['is_super_admin'] ?? false),
                'password' => Str::random(64),
            ])->save();

            $kind = $this->kind($user);
            $this->audit->record("{$kind}.created", $user, Audit::diff([], [
                'name' => $user->name, 'email' => $user->email, 'is_super_admin' => $user->is_super_admin,
            ]));

            if ($shop !== null) {
                $merchant = $user->merchant()->create($shop + ['is_active' => true]);
                $this->audit->record('shop.created', $merchant, Audit::diff([], ['name' => $merchant->name]));
            }

            $this->invite($user, 'invite_sent');

            return $user;
        });
    }

    /**
     * @param  array<string, mixed>  $data  name, email (Invited only), is_super_admin
     * @param  array<string, mixed>|null  $shop  merchant columns
     */
    public function update(User $user, array $data, ?array $shop = null): void
    {
        DB::transaction(function () use ($user, $data, $shop): void {
            $this->lock($user);
            $kind = $this->kind($user);
            $data = array_intersect_key($data, array_flip(['name', 'email', 'is_super_admin']));
            if (isset($data['email'])) {
                $data['email'] = Email::normalise($data['email']);
            }

            $emailChanged = isset($data['email']) && $data['email'] !== $user->email;
            if ($emailChanged && $user->accountStatus() !== AccountStatus::Invited) {
                throw new AccountRuleException('The email can only be changed while the invite is pending.');
            }

            $flag = $kind === 'admin' && array_key_exists('is_super_admin', $data) && (bool) $data['is_super_admin'] !== (bool) $user->is_super_admin;
            $newFlag = (bool) ($data['is_super_admin'] ?? false);
            unset($data['is_super_admin']);
            if ($flag && ! $newFlag) {
                $this->guardRemoval($user, 'remove your own super admin access', 'demote the last active super admin');
            }

            $emailChanged && Password::broker('invites')->deleteToken($user); // the old link dies with the old address
            $old = $user->only(array_keys($data));
            $user->fill($data)->save();
            $changes = Audit::diff($old, $user->only(array_keys($data)));
            $changes && $this->audit->record("{$kind}.updated", $user, $changes);

            if ($flag) {
                $user->forceFill(['is_super_admin' => $newFlag])->save();
                $this->audit->record('admin.super_admin_changed', $user, ['is_super_admin' => [! $newFlag, $newFlag]]);
            }

            if ($shop !== null && $user->merchant) {
                $user->merchant->fill($shop);
                $shopChanges = Audit::diff($user->merchant->getOriginal(), $user->merchant->getDirty());
                $user->merchant->save();
                $shopChanges && $this->audit->record('shop.updated', $user->merchant, $shopChanges);
            }

            $emailChanged && $this->invite($user, 'invite_resent');
        });
    }

    public function resendInvite(User $user): void
    {
        DB::transaction(function () use ($user): void {
            $this->lock($user);
            if ($user->accountStatus() !== AccountStatus::Invited) {
                throw new AccountRuleException('Only accounts that have not accepted their invite can be sent a new one.');
            }

            $this->invite($user, 'invite_resent');
        });
    }

    /** Admins get a new invite-page link; partners get the app's own forgot-password code. */
    public function sendPasswordReset(User $user): void
    {
        $role = $user->role;
        if ($user->accountStatus() !== AccountStatus::Active || ! in_array($role, [Role::Admin, Role::Merchant], true)) {
            throw new AccountRuleException('A password reset can only be sent to an active admin or partner.');
        }

        DB::transaction(function () use ($user, $role): void {
            if ($role === Role::Admin) {
                $user->notify(new InviteNotification(Password::broker('invites')->createToken($user), reset: true));
            } else {
                $this->codes->send($user, EmailCodePurpose::Reset);
            }
            $this->audit->record($this->kind($user).'.password_reset_sent', $user);
        });
    }

    public function deactivate(User $user): void
    {
        DB::transaction(function () use ($user): void {
            $this->lock($user);
            if ($user->accountStatus() !== AccountStatus::Active) {
                throw new AccountRuleException('Only active accounts can be deactivated.');
            }
            $this->guardRemoval($user, 'deactivate yourself', 'deactivate the last active super admin');

            $user->forceFill(['deactivated_at' => now()])->save();
            $user->tokens()->delete();
            $this->audit->record($this->kind($user).'.deactivated', $user, Audit::diff([], ['deactivated_at' => $user->deactivated_at->toIso8601String()]));

            if ($user->role === Role::Admin) {
                $this->endPanelSessions($user);
            }
            // A shop an admin already hid keeps its reason; the shop stays hidden after reactivation either way.
            if ($user->role === Role::Merchant && ($shop = $user->merchant) && $shop->is_active) {
                $shop->update(['is_active' => false, 'unlisted_reason' => self::DEACTIVATED_REASON]); // nobody can order from an unmanned stall
                $this->audit->record('shop.unlisted', $shop, ['is_active' => [true, false], 'unlisted_reason' => [null, self::DEACTIVATED_REASON]]);
            }
        });
    }

    /** The shop stays unlisted: an admin lists it again on the Shops screen. */
    public function reactivate(User $user): void
    {
        DB::transaction(function () use ($user): void {
            $this->lock($user);
            if ($user->accountStatus() !== AccountStatus::Deactivated) {
                throw new AccountRuleException('Only deactivated accounts can be reactivated.');
            }

            $before = $user->deactivated_at->toIso8601String();
            $user->forceFill(['deactivated_at' => null])->save();
            $this->audit->record($this->kind($user).'.reactivated', $user, ['deactivated_at' => [$before, null]]);
        });
    }

    /** `studyfuel:make-admin`: a super admin account, or promote an existing admin; Invited accounts get the link again. */
    public function makeSuperAdmin(string $email, string $name): User
    {
        return DB::transaction(function () use ($email, $name): User {
            $user = User::where('email', Email::normalise($email))->lockForUpdate()->first();
            if ($user && $user->role !== Role::Admin) {
                throw new AccountRuleException('That email belongs to a student or partner account.');
            }
            if (! $user) {
                return $this->create(Role::Admin, ['name' => $name, 'email' => $email, 'is_super_admin' => true]);
            }

            $user->forceFill(['is_super_admin' => true])->save();
            $user->accountStatus() === AccountStatus::Invited && $this->invite($user, 'invite_resent');

            return $user;
        });
    }

    /** Fresh token (the old one stops working) and the mail. */
    private function invite(User $user, string $action): void
    {
        $user->notify(new InviteNotification(Password::broker('invites')->createToken($user)));
        $this->audit->record($this->kind($user).'.'.$action, $user);
    }

    /** Row lock plus a re-read, so the state checks that follow see what a concurrent request committed. */
    private function lock(User $user): void
    {
        $user->setRawAttributes(User::whereKey($user->id)->lockForUpdate()->firstOrFail()->getAttributes(), true);
    }

    /** Self and last-active-super-admin guards of deactivate and demote. */
    private function guardRemoval(User $user, string $selfMessage, string $lastMessage): void
    {
        if ($user->id === auth()->id()) {
            throw new AccountRuleException("You cannot {$selfMessage}.");
        }

        if (! $user->is_super_admin || $user->accountStatus() !== AccountStatus::Active) {
            return;
        }
        $others = User::query()->where('role', Role::Admin)->where('is_super_admin', true)
            ->whereNotNull('email_verified_at')->whereNull('deactivated_at')->whereKeyNot($user->id)
            ->lockForUpdate()->limit(1)->pluck('id'); // FOR UPDATE cannot sit on count()
        if ($others->isEmpty()) {
            throw new AccountRuleException("You cannot {$lastMessage}.");
        }
    }

    private function endPanelSessions(User $user): void
    {
        $user->forceFill(['remember_token' => Str::random(60)])->save(); // ends "remember me" logins
        // shortcut: only the database session driver can be swept per user; for others canAccessPanel() rejects the next request anyway.
        if (config('session.driver') === 'database') {
            DB::table(config('session.table', 'sessions'))->where('user_id', $user->id)->delete();
        }
    }

    private function kind(User $user): string
    {
        return match ($user->role) {
            Role::Admin => 'admin',
            Role::Merchant => 'partner',
            Role::Student => 'student',
        };
    }
}
