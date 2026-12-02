<?php

namespace App\Http\Controllers\Browse;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;

class TagController extends Controller
{
    /** The 10 tags used by the most visible foods (active food of an active merchant); ties by name. */
    public function popular(): JsonResponse
    {
        $tags = DB::table('tags')
            ->join('food_tag', 'food_tag.tag_id', '=', 'tags.id')
            ->join('foods', 'foods.id', '=', 'food_tag.food_id')
            ->join('merchants', 'merchants.id', '=', 'foods.merchant_id')
            ->where('foods.is_active', true)
            ->whereNull('foods.deleted_at')
            ->where('merchants.is_active', true)
            ->groupBy('tags.id', 'tags.slug', 'tags.name')
            ->orderByRaw('count(distinct foods.id) desc')
            ->orderBy('tags.name')
            ->limit(10)
            ->selectRaw('tags.slug, tags.name, count(distinct foods.id) as food_count')
            ->get();

        return response()->json(['data' => $tags->map(fn ($t) => [
            'slug' => $t->slug,
            'name' => $t->name,
            'food_count' => (int) $t->food_count,
        ])->all()]);
    }
}
