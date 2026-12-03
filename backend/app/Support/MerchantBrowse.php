<?php

namespace App\Support;

use App\Models\Merchant;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Fills the computed MerchantSummary fields (`derived_tags`, `is_open_now` = hours open and not paused) on a set of merchants
 * with a constant number of queries, however many merchants there are.
 */
final class MerchantBrowse
{
    /**
     * @param  Collection<int, Merchant>  $merchants
     * @return Collection<int, Merchant>
     */
    public static function prepare(Collection $merchants): Collection
    {
        if ($merchants->isEmpty()) {
            return $merchants;
        }

        $merchants->loadMissing('hours'); // one query for all merchants

        // A merchant's tags are derived: distinct tag names of its ACTIVE foods. One query for all merchants.
        $tags = DB::table('foods')
            ->join('food_tag', 'food_tag.food_id', '=', 'foods.id')
            ->join('tags', 'tags.id', '=', 'food_tag.tag_id')
            ->where('foods.is_active', true)
            ->whereNull('foods.deleted_at')
            ->whereIn('foods.merchant_id', $merchants->modelKeys())
            ->distinct()
            ->orderBy('tags.name')
            ->get(['foods.merchant_id', 'tags.name'])
            ->groupBy('merchant_id');

        $now = CarbonImmutable::now();

        foreach ($merchants as $merchant) {
            $merchant->setAttribute('derived_tags', ($tags[$merchant->id] ?? collect())->pluck('name')->all());
            $merchant->setAttribute('is_open_now', ! $merchant->isPaused() && OpeningHours::isOpen($merchant->hours, $now));
        }

        return $merchants;
    }

    /** Absolute URL of a stored image on the request host (so the emulator at 10.0.2.2 can reach it; never APP_URL), or null. */
    public static function imageUrl(?string $path): ?string
    {
        return $path === null ? null : url('/media/'.$path);
    }
}
