<?php

namespace App\Http\Resources;

use App\Models\Order;
use Carbon\CarbonInterface;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Expects `merchant` and `items` loaded.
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
                'food_id' => $item->food_id,
                'name' => $item->name,
                'unit_price_sen' => $item->unit_price_sen,
                'quantity' => $item->quantity,
                'line_total_sen' => $item->line_total_sen,
            ])->all(),
            'total_sen' => $this->total_sen,
            'created_at' => self::iso($this->created_at),
            'expires_at' => self::iso($this->expires_at),
            'paid_at' => self::iso($this->paid_at),
            'ready_at' => self::iso($this->paid_at?->addMinutes(config('studyfuel.prep_minutes'))),
        ];
    }

    /** ISO 8601 in the campus timezone (+08:00). */
    private static function iso(?CarbonInterface $time): ?string
    {
        return $time?->toImmutable()->setTimezone(config('studyfuel.timezone'))->toIso8601String();
    }
}
