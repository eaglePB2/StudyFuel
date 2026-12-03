<?php

namespace App\Http\Resources;

use App\Models\Merchant;
use App\Models\MerchantHour;
use Illuminate\Http\Request;

/** @mixin Merchant */
class MerchantResource extends MerchantSummaryResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return parent::toArray($request) + [
            'description' => $this->description,
            'address' => $this->address,
            'phone' => $this->phone,
            'email' => $this->email,
            'hours' => self::hoursOf($this->resource),
        ];
    }

    /** @return list<array<string, mixed>> open days, in the browse shape (also the Store resource) */
    public static function hoursOf(Merchant $merchant): array
    {
        return $merchant->hours->map(fn (MerchantHour $h) => [
            'weekday' => $h->weekday,
            'opens_at' => self::hm($h->opens_at),
            'closes_at' => self::hm($h->closes_at),
            'break_starts_at' => self::hm($h->break_starts_at),
            'break_ends_at' => self::hm($h->break_ends_at),
        ])->all();
    }

    /** 'HH:MM:SS' from Postgres to 'HH:MM'. */
    private static function hm(?string $time): ?string
    {
        return $time === null ? null : substr($time, 0, 5);
    }
}
