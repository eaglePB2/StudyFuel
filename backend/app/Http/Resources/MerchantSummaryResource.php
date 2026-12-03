<?php

namespace App\Http\Resources;

use App\Models\Merchant;
use App\Support\MerchantBrowse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Expects `derived_tags` and `is_open_now` to be set by MerchantBrowse::prepare().
 *
 * @mixin Merchant
 */
class MerchantSummaryResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'image_url' => MerchantBrowse::imageUrl($this->image_path),
            'tags' => $this->getAttribute('derived_tags'),
            'is_open_now' => $this->getAttribute('is_open_now'),
            'is_paused' => $this->isPaused(),
            'paused_until' => $this->pausedUntilIso(),
        ];
    }
}
