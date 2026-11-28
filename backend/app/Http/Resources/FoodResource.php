<?php

namespace App\Http\Resources;

use App\Models\Food;
use Illuminate\Http\Request;

/** @mixin Food */
class FoodResource extends FoodSummaryResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return array_merge(parent::toArray($request), [
            'description' => $this->description,
            'tags' => $this->tags->sortBy('name')->pluck('name')->values()->all(),
            'stock' => $this->stock,
            // Full summary (tags + is_open_now) so the app can show open/closed.
            'merchant' => new MerchantSummaryResource($this->merchant),
        ]);
    }
}
