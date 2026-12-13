<?php

namespace App\Http\Resources;

use App\Enums\OrderStatus;
use App\Models\Order;
use Carbon\CarbonInterface;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Expects `merchant` and `items.rating` loaded.
 *
 * @mixin Order
 */
class OrderResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'code' => $this->code,
            'status' => $this->status->value,
            'merchant' => ['id' => $this->merchant->id, 'name' => $this->merchant->name],
            'items' => $this->items->map(fn ($item) => [
                'id' => $item->id,
                'food_id' => $item->food_id,
                'name' => $item->name,
                'unit_price_sen' => $item->unit_price_sen,
                'quantity' => $item->quantity,
                'line_total_sen' => $item->line_total_sen,
                'rating' => $item->rating ? (new RatingResource($item->rating))->resolve() : null,
            ])->all(),
            'total_sen' => $this->total_sen,
            'created_at' => self::iso($this->created_at),
            'expires_at' => self::iso($this->expires_at),
            'paid_at' => self::iso($this->paid_at),
            'pickup_at' => self::iso($this->pickup_at),
            'ready_at' => self::iso($this->estimatedReadyAt()),
            'pickup_token' => $this->status->isActive() ? $this->pickup_token : null,
            'status_times' => collect(OrderStatus::chain())
                ->mapWithKeys(fn (OrderStatus $s) => [$s->value => self::iso($this->{$s->timestampColumn()})])->all(),
            'can_rate' => $this->status === OrderStatus::Collected,
            'refund' => self::refund($this->resource),
        ];
    }

    /** @return array{at: string, reason: string|null}|null */
    public static function refund(Order $order): ?array
    {
        return $order->status === OrderStatus::Refunded ? ['at' => self::iso($order->refunded_at), 'reason' => $order->refund_reason] : null;
    }

    /** ISO 8601 in the campus timezone (+08:00). */
    public static function iso(?CarbonInterface $time): ?string
    {
        return $time?->toImmutable()->setTimezone(config('studyfuel.timezone'))->toIso8601String();
    }
}
