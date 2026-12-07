<?php

namespace App\Services\Admin;

use App\Enums\AccountStatus;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\Merchant;
use App\Models\User;
use App\Notifications\CatalogueModerated;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * Hide and restore a shop, a food or a review the same way (docs/admin/af-p2-catalogue.md): a reason when hiding,
 * the audit entry and the rating cache in the same transaction, an optional queued mail to the partner.
 * Rule violations throw AccountRuleException (the panel turns them into a notification).
 */
class Moderation
{
    /** Audit verb of a restore, per kind: `shop.listed`, `food.restored`, `review.unhidden`. */
    private const RESTORED = ['shop' => 'listed', 'food' => 'restored', 'review' => 'unhidden'];

    public function __construct(private readonly Audit $audit) {}

    public function isHidden(Model $subject): bool
    {
        return match (true) {
            $subject instanceof Merchant => ! $subject->is_active,
            $subject instanceof Food => $subject->admin_hidden_at !== null,
            $subject instanceof FoodRating => $subject->hidden_at !== null,
        };
    }

    public function hide(Model $subject, string $reason, bool $email = false): void
    {
        $reason = trim($reason);
        if (mb_strlen($reason) < 5 || mb_strlen($reason) > 300) {
            throw new AccountRuleException('Give a reason of 5 to 300 characters.');
        }

        $this->change($subject, $reason, $email);
    }

    public function restore(Model $subject, bool $email = false): void
    {
        $this->change($subject, null, $email);
    }

    /** $reason null = restore. */
    private function change(Model $subject, ?string $reason, bool $email): void
    {
        $hide = $reason !== null;

        DB::transaction(function () use ($subject, $reason, $hide, $email): void {
            // Same lock order as RatingController: the food first, so a review change never races a new rating.
            $food = $subject instanceof FoodRating ? Food::withTrashed()->whereKey($subject->food_id)->lockForUpdate()->firstOrFail() : null;
            $subject->setRawAttributes($subject->newQueryWithoutScopes()->whereKey($subject->getKey())->lockForUpdate()->firstOrFail()->getAttributes(), true);

            $this->guard($subject, $hide);
            [$kind, $reasonColumn, $values] = match (true) {
                $subject instanceof Merchant => ['shop', 'unlisted_reason', ['is_active' => ! $hide]],
                $subject instanceof Food => ['food', 'admin_hidden_reason', ['admin_hidden_at' => $hide ? now() : null]],
                $subject instanceof FoodRating => ['review', 'hidden_reason', ['hidden_at' => $hide ? now() : null]],
            };

            $oldReason = $subject->getAttribute($reasonColumn);
            $subject->forceFill($values + [$reasonColumn => $reason])->save();
            $food?->refreshRating();

            $this->audit->record($kind.'.'.($hide ? 'hidden' : self::RESTORED[$kind]), $subject, [
                'hidden' => [! $hide, $hide], 'reason' => [$oldReason, $reason],
            ]);

            $email && $this->mail($subject, $hide, $reason);
        });
    }

    private function guard(Model $subject, bool $hide): void
    {
        if ($subject instanceof Food && $subject->trashed()) {
            throw new AccountRuleException('A removed food cannot be hidden or restored. It is the partner\'s to delete.');
        }
        if ($this->isHidden($subject) === $hide) {
            throw new AccountRuleException($hide ? 'It is already hidden.' : 'It is not hidden.');
        }
        if (! $hide && $subject instanceof Merchant && $subject->user->deactivated_at !== null) {
            throw new AccountRuleException('Reactivate the partner first.');
        }
    }

    /** Only to an active partner account; a deactivated or never-accepted one cannot read it. */
    private function mail(Model $subject, bool $hide, ?string $reason): void
    {
        // Read the shop afresh: the panel's rows carry a trimmed `merchant` relation without its user_id.
        $shopId = match (true) {
            $subject instanceof Merchant => $subject->id,
            $subject instanceof Food => $subject->merchant_id,
            $subject instanceof FoodRating => $subject->food->merchant_id,
        };
        $partner = Merchant::with('user')->findOrFail($shopId)->user;
        if ($partner->accountStatus() !== AccountStatus::Active) {
            return;
        }

        $what = match (true) {
            $subject instanceof Merchant => "Shop \"{$subject->name}\"",
            $subject instanceof Food => "Food \"{$subject->name}\"",
            $subject instanceof FoodRating => 'Review of "'.$subject->food->name.'": "'.Str::limit($subject->comment ?? "{$subject->stars} stars, no comment", 80).'"',
        };
        $partner->notify(new CatalogueModerated($what, $hide, $reason));
    }
}
