<?php

namespace App\Http\Resources;

use App\Models\FoodRating;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Expects `user` loaded. The reviewer is shortened and never carries the email.
 *
 * @mixin FoodRating
 */
class ReviewResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'stars' => $this->stars,
            'comment' => $this->comment,
            'reviewer' => $this->user->reviewerName(),
            'created_at' => OrderResource::iso($this->created_at),
            'updated_at' => OrderResource::iso($this->updated_at),
        ];
    }
}
