<?php

namespace App\Http\Resources;

use App\Models\FoodRating;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The stall's view of a rating (docs/api/partner-dashboard-v1.md). Expects `user` and `food` loaded. Never the email or phone.
 *
 * @mixin FoodRating
 */
class PartnerReviewResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'stars' => $this->stars,
            'comment' => $this->comment,
            'reviewer' => $this->user->reviewerName(),
            'food_name' => $this->food->name,
            'hidden' => $this->hidden_at === null ? null : ['reason' => $this->hidden_reason],
            'updated_at' => OrderResource::iso($this->updated_at),
        ];
    }
}
