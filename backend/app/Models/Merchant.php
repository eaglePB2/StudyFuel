<?php

namespace App\Models;

use Database\Factories\MerchantFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable(['user_id', 'name', 'description', 'address', 'phone', 'email', 'image_path', 'is_active'])]
class Merchant extends Model
{
    /** @use HasFactory<MerchantFactory> */
    use HasFactory;

    /** @return array<string, string> */
    protected function casts(): array
    {
        return ['is_active' => 'boolean', 'paused_at' => 'datetime', 'paused_until' => 'datetime'];
    }

    /** Paused = paused_at set and not run out yet (docs/api/partner-store-v1.md); a timed pause just stops counting. */
    public function isPaused(): bool
    {
        return $this->paused_at !== null && ($this->paused_until === null || $this->paused_until->isFuture());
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
