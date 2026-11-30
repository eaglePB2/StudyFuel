<?php

namespace App\Http\Resources;

use App\Models\Food;
use App\Support\MerchantBrowse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Only visible food is ever serialised, so `available` is just `stock > 0`.
 *
 * @mixin Food
 */
class FoodSummaryResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'price_sen' => $this->price_sen,
            'image_url' => MerchantBrowse::imageUrl($this->image_path),
            'available' => $this->stock > 0,
            'rating' => $this->rating_count === 0
                ? null
                : ['average' => (float) $this->rating_average, 'count' => $this->rating_count],
            'merchant' => ['id' => $this->merchant->id, 'name' => $this->merchant->name],
        ];
    }
}
