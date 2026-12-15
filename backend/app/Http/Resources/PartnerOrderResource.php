<?php

namespace App\Http\Resources;

use App\Enums\OrderStatus;
use App\Models\Order;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The stall's view of an order (docs/api/partner-orders-v1.md). Expects `user` and `items` loaded.
 * Never carries the pickup token.
 *
 * @mixin Order
 */
class PartnerOrderResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'code' => $this->code,
            'status' => $this->status->value,
            'customer' => $this->user->reviewerName(),
            'items' => $this->items->map(fn ($item) => ['name' => $item->name, 'quantity' => $item->quantity])->all(),
            'item_count' => $this->items->sum('quantity'),
            'total_sen' => $this->total_sen,
            'paid_at' => OrderResource::iso($this->paid_at),
            'pickup_at' => OrderResource::iso($this->pickup_at),
            'refunded_at' => OrderResource::iso($this->refunded_at),
            'ready_at' => OrderResource::iso($this->estimatedReadyAt()),
            'status_times' => collect(OrderStatus::chain())
                ->mapWithKeys(fn (OrderStatus $s) => [$s->value => OrderResource::iso($this->{$s->timestampColumn()})])->all(),
        ];
    }
}
