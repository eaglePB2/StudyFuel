<?php

namespace App\Models;

use Database\Factories\MerchantFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable(['user_id', 'name', 'description', 'address', 'phone', 'email', 'image_path', 'is_active', 'unlisted_reason', 'slot_capacity'])]
class Merchant extends Model
{
    /** @use HasFactory<MerchantFactory> */
    use HasFactory;

    /** @return array<string, string> */
    protected function casts(): array
    {
        return ['is_active' => 'boolean', 'paused_at' => 'datetime', 'paused_until' => 'datetime', 'slot_capacity' => 'integer'];
    }

    /** Paused = paused_at set and not run out yet (docs/api/partner-store-v1.md); a timed pause just stops counting. */
    public function isPaused(): bool
    {
        return $this->paused_at !== null && ($this->paused_until === null || $this->paused_until->isFuture());
    }

    /** In SQL, the same rule as isPaused(). @param Builder<Merchant> $query */
    public function scopePausedNow(Builder $query, bool $paused = true): void
    {
        $isPaused = fn (Builder $w) => $w->whereNotNull('paused_at')
            ->where(fn (Builder $u) => $u->whereNull('paused_until')->orWhere('paused_until', '>', now()));

        $paused ? $query->where($isPaused) : $query->whereNot($isPaused);
    }

    /** Adds `rating_average`: the shop's mean of its visible ratings (trashed foods included), rounded to 1 decimal, null when none. @param Builder<Merchant> $query */
    public function scopeWithRatingAverage(Builder $query): void
    {
        $query->addSelect(['rating_average' => FoodRating::query()->selectRaw('round(avg(stars), 1)')->whereNull('hidden_at')
            ->whereIn('food_id', Food::withTrashed()->select('id')->whereColumn('merchant_id', 'merchants.id'))]);
    }

    /** ISO time a timed pause ends; null when not paused or paused until reopened. */
    public function pausedUntilIso(): ?string
    {
        return $this->isPaused() ? $this->paused_until?->setTimezone(config('studyfuel.timezone'))->toIso8601String() : null;
    }

    /** @return BelongsTo<User, $this> */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Open days only, ordered by weekday.
     *
     * @return HasMany<MerchantHour, $this>
     */
    public function hours(): HasMany
    {
        return $this->hasMany(MerchantHour::class)->orderBy('weekday');
    }

    /** @return HasMany<Food, $this> */
    public function foods(): HasMany
    {
        return $this->hasMany(Food::class);
    }
}
