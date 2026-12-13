<?php

namespace App\Http\Resources;

use App\Models\Order;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * List row. Expects `merchant` and `items` loaded.
 *
 * @mixin Order
 */
class OrderSummaryResource extends JsonResource
{
    private const SUMMARY_LINES = 3;

    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        $lines = $this->items->map(fn ($item) => "{$item->quantity}× {$item->name}");
        $more = $lines->count() - self::SUMMARY_LINES;

        return [
            'id' => $this->id,
            'code' => $this->code,
            'status' => $this->status->value,
            'merchant' => ['id' => $this->merchant->id, 'name' => $this->merchant->name],
            'items_summary' => $lines->take(self::SUMMARY_LINES)->implode(', ').($more > 0 ? " +{$more} more" : ''),
            'item_count' => $this->items->sum('quantity'),
            'total_sen' => $this->total_sen,
            'paid_at' => OrderResource::iso($this->paid_at),
            'pickup_at' => OrderResource::iso($this->pickup_at),
            'ready_at' => OrderResource::iso($this->estimatedReadyAt()),
            'collected_at' => OrderResource::iso($this->collected_at),
            'refund' => OrderResource::refund($this->resource),
        ];
    }
}
