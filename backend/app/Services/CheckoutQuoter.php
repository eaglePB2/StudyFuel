<?php

namespace App\Services;

use App\Enums\ApiError;
use App\Exceptions\ApiException;
use App\Http\Resources\MerchantSummaryResource;
use App\Models\Food;
use App\Models\Merchant;
use App\Support\MerchantBrowse;
use App\Support\OpeningHours;
use Carbon\CarbonImmutable;

/**
 * The order rules of docs/api/checkout-v1.md in one place: `quote` prices a cart, `POST /orders` runs it
 * again before creating anything, and capture reuses `stockProblem`. Never writes.
 */
final class CheckoutQuoter
{
    /**
     * @param  list<array{food_id: int, quantity: int}>  $items  already validated, in request order
     * @return array<string, mixed> the Quote resource
     */
    public function quote(int $merchantId, array $items): array
    {
        $merchant = Merchant::query()->find($merchantId) ?? throw new ApiException(ApiError::NotFound);
        MerchantBrowse::prepare($merchant->newCollection([$merchant])); // tags, is_open_now, hours

        $foods = Food::visibleToStudents()
            ->where('foods.merchant_id', $merchant->id)
            ->whereIn('foods.id', array_column($items, 'food_id'))
            ->get()->keyBy('id');

        $lines = array_map(fn (array $item) => self::line($foods->get($item['food_id']), $item), $items);
        $blocking = self::blocking($merchant);

        return [
            'merchant' => (new MerchantSummaryResource($merchant))->resolve(),
            'lines' => $lines,
            'total_sen' => array_sum(array_map(fn (array $l) => $l['problem'] === null ? $l['line_total_sen'] : 0, $lines)),
            'blocking' => $blocking,
            'can_order' => $blocking === null && collect($lines)->every(fn (array $l) => $l['problem'] === null),
            'prep_minutes' => config('studyfuel.prep_minutes'),
            'slots' => PickupSlots::listing($merchant, CarbonImmutable::now()),
        ];
    }

    /** `sold_out` / `insufficient_stock` / null for `$quantity` of a food (also the check under lock at capture). */
    public static function stockProblem(Food $food, int $quantity): ?string
    {
        return match (true) {
            $food->stock <= 0 => 'sold_out',
            $quantity > $food->stock => 'insufficient_stock',
            default => null,
        };
    }

    /** @param  array{food_id: int, quantity: int}  $item */
    private static function line(?Food $food, array $item): array
    {
        if ($food === null) { // missing, another stall's, off the menu or hidden by an admin
            return ['food_id' => $item['food_id'], 'name' => null, 'unit_price_sen' => null, 'quantity' => $item['quantity'],
                'line_total_sen' => 0, 'stock' => null, 'problem' => 'unavailable'];
        }

        return ['food_id' => $food->id, 'name' => $food->name, 'unit_price_sen' => $food->price_sen, 'quantity' => $item['quantity'],
            'line_total_sen' => $food->price_sen * $item['quantity'], 'stock' => $food->stock,
            'problem' => self::stockProblem($food, $item['quantity'])];
    }

    /** First failing merchant rule, in contract order. `closing_soon`: fewer than the cutoff minutes left. */
    public static function blocking(Merchant $merchant): ?string
    {
        if (! $merchant->is_active) {
            return 'merchant_unavailable';
        }

        $left = OpeningHours::secondsUntilClose($merchant->hours, CarbonImmutable::now());
        if ($left === null) {
            return 'merchant_closed';
        }

        if ($merchant->isPaused()) {
            return 'merchant_paused';
        }

        return $left < config('studyfuel.order_cutoff_minutes') * 60 ? 'closing_soon' : null;
    }
}
