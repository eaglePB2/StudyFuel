<?php

namespace App\Http\Resources;

use App\Models\Merchant;
use App\Support\MerchantBrowse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The stall's view of its own shop (docs/api/partner-store-v1.md). Expects `hours` loaded and `is_open_now`
 * set by MerchantBrowse::prepare().
 *
 * @mixin Merchant
 */
class StoreResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'description' => $this->description,
            'address' => $this->address,
            'phone' => $this->phone,
            'email' => $this->email,
            'image_url' => MerchantBrowse::imageUrl($this->image_path),
            'is_active' => $this->is_active,
            'admin_hidden' => ! $this->is_active && $this->unlisted_reason !== null ? ['reason' => $this->unlisted_reason] : null,
            'is_open_now' => $this->getAttribute('is_open_now'),
            'pause' => ['paused' => $this->isPaused(), 'paused_until' => $this->pausedUntilIso()],
            'slot_capacity' => $this->slot_capacity,
            'hours' => MerchantResource::hoursOf($this->resource),
        ];
    }
}
