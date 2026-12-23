<?php

namespace App\Models;

use App\Enums\OrderStatus;
use Carbon\CarbonImmutable;
use Closure;
use Database\Factories\OrderFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Facades\DB;
use LogicException;

#[Fillable(['code', 'user_id', 'merchant_id', 'status', 'total_sen', 'expires_at', 'paid_at', 'pickup_token', 'preparing_at', 'marked_ready_at', 'collected_at', 'refunded_at', 'refund_reason', 'pickup_at'])]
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
            'refunded_at' => 'datetime',
            'pickup_at' => 'datetime',
        ];
    }

    /** 32 random bytes, base64url without padding: 43 chars. Set in the transaction that marks the order paid. */
    public static function newPickupToken(): string
    {
        return rtrim(strtr(base64_encode(random_bytes(32)), '+/', '-_'), '=');
    }

    /** Estimate shown to the student (the stall's actual time is `marked_ready_at`): the slot, else payment + prep. */
    public function estimatedReadyAt(): ?CarbonImmutable
    {
        if ($this->pickup_at !== null && $this->paid_at !== null) {
            return $this->pickup_at->toImmutable();
        }

        return $this->paid_at?->toImmutable()->addMinutes(config('studyfuel.prep_minutes'));
    }

    /** Dev stand-in for stall actions. Throws ModelNotFoundException or LogicException. */
    public static function advanceByCode(string $code, ?OrderStatus $to): static
    {
        return static::advanceLocked(static::query()->where('code', $code), $to);
    }

    /**
     * The one locked transition (dev command, partner advance and handover): finds the order in `$scope` under
     * lockForUpdate, runs `$guard` on it (inside the lock), then advances. Throws ModelNotFoundException or
     * LogicException (null `$to`, same/backwards move, or an order that was never paid).
     *
     * @param  Builder<static>  $scope
     * @param  (Closure(static): void)|null  $guard
     */
    public static function advanceLocked(Builder $scope, ?OrderStatus $to, ?Closure $guard = null): static
    {
        return DB::transaction(function () use ($scope, $to, $guard) {
            $order = $scope->lockForUpdate()->firstOrFail();
            $guard?->__invoke($order);

            return $order->advanceTo($to ?? throw new LogicException('Status must be preparing, ready or collected.'));
        });
    }

    /**
     * Moves forward along paid -> preparing -> ready -> collected, stamping every step passed on the way.
     * Callers lock the row first (see `advanceLocked`).
     */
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
     * when it changes (the `orders:expire` scheduler is the sweep; this is the backstop).
     */
    public function expireIfDue(): static
    {
        if ($this->status === OrderStatus::PendingPayment && ! $this->isCaptured() && $this->expires_at->isPast()) {
            $this->update(['status' => OrderStatus::Expired]);
        }

        return $this;
    }

    /**
     * The one rule for a charged order: once the gateway holds a capture id, nothing may expire or cancel it;
     * the capture retry finishes it paid. Every expire/cancel path checks this (or the `uncaptured` scope).
     */
    public function isCaptured(): bool
    {
        return $this->payment?->capture_id !== null;
    }

    /** @param Builder<static> $query */
    public function scopeUncaptured(Builder $query): void
    {
        $query->whereDoesntHave('payment', fn (Builder $p) => $p->whereNotNull('capture_id'));
    }

    /** Unpaid, uncharged and past `expires_at`: the one rule behind the lazy check, checkout and `orders:expire`. @param Builder<static> $query */
    public function scopeExpirable(Builder $query): void
    {
        $query->where('status', OrderStatus::PendingPayment)->uncaptured()->where('expires_at', '<=', now());
    }

    /** The one "picked up" rule: collected, or refunded after pickup (`collected_at` set). */
    public function scopePickedUp(Builder $query): void
    {
        $query->where(fn (Builder $q) => $q->where('status', OrderStatus::Collected)
            ->orWhere(fn (Builder $r) => $r->where('status', OrderStatus::Refunded)->whereNotNull('collected_at')));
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
