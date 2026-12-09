<?php

namespace App\Enums;

enum OrderStatus: string
{
    case PendingPayment = 'pending_payment';
    case Paid = 'paid';
    case Preparing = 'preparing';
    case Ready = 'ready';
    case Collected = 'collected';
    case Failed = 'failed';
    case Expired = 'expired';
    case Cancelled = 'cancelled';
    /** Final: set only by an admin refund (docs/admin/af-p3-orders.md). Kept out of the chain, so stall queues, sales and handover never see it. */
    case Refunded = 'refunded';

    /** The paid lifecycle, forward only. The single source of truth for transitions and their timestamps. */
    private const CHAIN = [self::Paid, self::Preparing, self::Ready, self::Collected];

    /** @return list<self> */
    public static function chain(): array
    {
        return self::CHAIN;
    }

    /** Orders the student still has to collect. @return list<self> */
    public static function active(): array
    {
        return [self::Paid, self::Preparing, self::Ready];
    }

    public function isActive(): bool
    {
        return in_array($this, self::active(), true);
    }

    public function isPaidOrLater(): bool
    {
        return in_array($this, self::CHAIN, true);
    }

    /** An admin can refund any order that was paid: the chain statuses (refunded itself is final). */
    public function isRefundable(): bool
    {
        return $this->isPaidOrLater();
    }

    /** Column that records when the order reached this step (null for statuses outside the chain). */
    public function timestampColumn(): ?string
    {
        return match ($this) {
            self::Paid => 'paid_at',
            self::Preparing => 'preparing_at',
            self::Ready => 'marked_ready_at',
            self::Collected => 'collected_at',
            default => null,
        };
    }

    public function canAdvanceTo(self $to): bool
    {
        return $this->isPaidOrLater() && $to->isPaidOrLater()
            && array_search($to, self::CHAIN, true) > array_search($this, self::CHAIN, true);
    }

    /** The steps passed through going from this status to `$to`, `$to` included. @return list<self> */
    public function stepsTo(self $to): array
    {
        $from = array_search($this, self::CHAIN, true);

        return array_slice(self::CHAIN, $from + 1, array_search($to, self::CHAIN, true) - $from);
    }
}
