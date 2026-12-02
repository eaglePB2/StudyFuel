<?php

namespace App\Http\Controllers\Orders;

use App\Enums\ApiError;
use App\Enums\OrderStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\RatingResource;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\OrderItem;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class RatingController extends Controller
{
    /**
     * Order of checks: not the student's item (404, nothing leaks) -> field validation (422) -> order not
     * collected (422 order_not_collected). The body is trimmed and "" becomes null by the global middleware.
     */
    public function update(Request $request, int $id): JsonResponse
    {
        $item = OrderItem::query()
            ->whereHas('order', fn ($q) => $q->where('user_id', $request->user()->id))
            ->with('order:id,user_id,status')
            ->findOrFail($id);

        $data = $request->validate([
            'stars' => ['required', 'integer:strict', 'between:1,5'],
            'comment' => ['nullable', 'string', 'max:500', 'not_regex:/\x00/'], // PostgreSQL text rejects NUL
        ]);

        if ($item->order->status !== OrderStatus::Collected) {
            return ApiError::OrderNotCollected->response();
        }

        // The food row lock serialises writers of the same food, so the recompute never races another rating.
        $rating = DB::transaction(function () use ($item, $data) {
            Food::withTrashed()->whereKey($item->food_id)->lockForUpdate()->first();

            $rating = FoodRating::query()->updateOrCreate(
                ['order_item_id' => $item->id],
                ['user_id' => $item->order->user_id, 'food_id' => $item->food_id, 'stars' => $data['stars'], 'comment' => $data['comment'] ?? null],
            );

            $stats = FoodRating::query()->where('food_id', $item->food_id)->whereNull('hidden_at')
                ->selectRaw('count(*) as n, coalesce(round(avg(stars), 2), 0) as average')->first();
            Food::withTrashed()->whereKey($item->food_id)->update(['rating_count' => $stats->n, 'rating_average' => $stats->average]);

            return $rating;
        });

        // Always 200 (a resource of a just-created model would answer 201).
        return response()->json(['data' => (new RatingResource($rating))->resolve()]);
    }
}
