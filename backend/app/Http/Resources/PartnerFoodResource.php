<?php

namespace App\Http\Resources;

use App\Models\Food;
use App\Support\MerchantBrowse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The stall's view of its own food (docs/api/partner-menu-v1.md). Expects `tags` loaded.
 *
 * @mixin Food
 */
class PartnerFoodResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'description' => $this->description,
            'price_sen' => $this->price_sen,
            'stock' => $this->stock,
            'is_active' => $this->is_active,
            'admin_hidden' => $this->admin_hidden_at === null ? null : ['at' => OrderResource::iso($this->admin_hidden_at), 'reason' => $this->admin_hidden_reason],
            'low_stock' => $this->stock <= config('studyfuel.low_stock_threshold'),
            'image_url' => MerchantBrowse::imageUrl($this->image_path),
            'tags' => $this->tags->sortBy('name')->pluck('name')->values()->all(),
            'rating_average' => $this->rating_average,
            'rating_count' => $this->rating_count,
            'updated_at' => OrderResource::iso($this->updated_at),
        ];
    }
}
