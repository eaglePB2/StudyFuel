<?php

namespace App\Http\Resources;

use App\Models\FoodRating;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/** @mixin FoodRating */
class RatingResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'stars' => $this->stars,
            'comment' => $this->comment,
            'updated_at' => OrderResource::iso($this->updated_at),
        ];
    }
}
