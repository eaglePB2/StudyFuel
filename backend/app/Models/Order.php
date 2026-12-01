<?php

namespace App\Models;

use App\Enums\OrderStatus;
use Carbon\CarbonImmutable;
use Database\Factories\OrderFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Facades\DB;
use LogicException;

#[Fillable(['code', 'user_id', 'merchant_id', 'status', 'total_sen', 'expires_at', 'paid_at', 'pickup_token', 'preparing_at', 'marked_ready_at', 'collected_at'])]
class Order extends Model
{
    /** @use HasFactory<OrderFactory> */
    use HasFactory;

    /** @return array<string, string> */
    protected function casts(): array
    {
        return [
            'status' => OrderStatus::class,
            'total_sen' => 'integer',
            'expires_at' => 'datetime',
            'paid_at' => 'datetime',
            'preparing_at' => 'datetime',
            'marked_ready_at' => 'datetime',
            'collected_at' => 'datetime',
        ];
    }

    /** 32 random bytes, base64url without padding: 43 chars. Set in the transaction that marks the order paid. */
    public static function newPickupToken(): string
    {
        return rtrim(strtr(base64_encode(random_bytes(32)), '+/', '-_'), '=');
    }

    /** Estimate shown to the student (the stall's actual time is `marked_ready_at`). */
    public function estimatedReadyAt(): ?CarbonImmutable
    {
        return $this->paid_at?->toImmutable()->addMinutes(config('studyfuel.prep_minutes'));
    }

    /**
     * Moves forward along paid -> preparing -> ready -> collected, stamping every step passed on the way.
     * Callers lock the row first (lockForUpdate in a transaction).
     */
    /** Dev stand-in for stall actions: lock the row, check, advance. Throws ModelNotFoundException or LogicException. */
    public static function advanceByCode(string $code, ?OrderStatus $to): static
    {
        return DB::transaction(function () use ($code, $to) {
            $order = static::query()->where('code', $code)->lockForUpdate()->firstOrFail();

            if ($to === null || ! $to->isPaidOrLater()) {
                throw new LogicException('Status must be preparing, ready or collected.');
            }

            return $order->advanceTo($to); // throws LogicException on same/backwards/unpaid
        });
    }

    public function advanceTo(OrderStatus $to): static
    {
        if (! $this->status->canAdvanceTo($to)) {
            throw new LogicException("Cannot move an order from {$this->status->value} to {$to->value}.");
        }
        $now = now();
        $attributes = ['status' => $to];
        foreach ($this->status->stepsTo($to) as $step) {
            $attributes[$step->timestampColumn()] = $now;
        }
        $this->update($attributes);

        return $this;
    }

    /**
     * An unpaid order past `expires_at` IS expired: every read and write calls this, and the status is saved
     * when it changes (no scheduler needed).
     */
    public function expireIfDue(): static
    {
        if ($this->status === OrderStatus::PendingPayment && $this->expires_at->isPast()) {
            $this->update(['status' => OrderStatus::Expired]);
        }

        return $this;
    }

    /** @return BelongsTo<User, $this> */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /** @return BelongsTo<Merchant, $this> */
    public function merchant(): BelongsTo
    {
        return $this->belongsTo(Merchant::class);
    }

    /** @return HasMany<OrderItem, $this> */
    public function items(): HasMany
    {
        return $this->hasMany(OrderItem::class)->orderBy('id');
    }

    /** @return HasOne<Payment, $this> */
    public function payment(): HasOne
    {
        return $this->hasOne(Payment::class);
    }
}
