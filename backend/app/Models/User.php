<?php

namespace App\Models;

use App\Enums\AccountStatus;
use App\Enums\EmailCodePurpose;
use App\Enums\Role;
use App\Services\EmailCodes;
use Database\Factories\UserFactory;
use Filament\Models\Contracts\FilamentUser;
use Filament\Panel;
use Illuminate\Contracts\Auth\MustVerifyEmail;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

#[Fillable(['name', 'email', 'phone', 'password'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable implements FilamentUser, MustVerifyEmail
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    /** Sends a 6-digit verification code instead of Laravel's signed link (docs/api/auth-v1.md). */
    public function sendEmailVerificationNotification(): void
    {
        app(EmailCodes::class)->send($this, EmailCodePurpose::Verify);
    }

    /** The admin panel: admins who finished the invite and are not deactivated (docs/admin/af-p1-accounts.md). */
    public function canAccessPanel(Panel $panel): bool
    {
        return $this->role === Role::Admin && $this->email_verified_at !== null && $this->deactivated_at === null;
    }

    /** Invited (admins/partners that never opened their link), else Active or Deactivated. Students are never Invited. */
    public function accountStatus(): AccountStatus
    {
        return match (true) {
            $this->role !== Role::Student && $this->email_verified_at === null => AccountStatus::Invited,
            $this->deactivated_at !== null => AccountStatus::Deactivated,
            default => AccountStatus::Active,
        };
    }

    /** The shop this (merchant-role) account owns. @return HasOne<Merchant, $this> */
    public function merchant(): HasOne
    {
        return $this->hasOne(Merchant::class, 'user_id');
    }

    /** "Aina binti Rahman" -> "Aina R."; a single word stays as is. Never the email. */
    public function reviewerName(): string
    {
        $words = preg_split('/\s+/u', trim($this->name), -1, PREG_SPLIT_NO_EMPTY);

        return count($words) > 1
            ? $words[0].' '.mb_strtoupper(mb_substr(end($words), 0, 1)).'.'
            : ($words[0] ?? '');
    }

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'deactivated_at' => 'datetime',
            'is_super_admin' => 'boolean',
            'password' => 'hashed',
            'role' => Role::class,
        ];
    }
}
