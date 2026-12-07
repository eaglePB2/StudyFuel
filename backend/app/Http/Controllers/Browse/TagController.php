<?php

namespace App\Http\Controllers\Browse;

use App\Http\Controllers\Controller;
use App\Models\Food;
use Illuminate\Http\JsonResponse;

class TagController extends Controller
{
    /** The 10 tags used by the most visible foods (`Food::visibleToStudents()`); ties by name. */
    public function popular(): JsonResponse
    {
        $tags = Food::visibleToStudents()
            ->join('food_tag', 'food_tag.food_id', '=', 'foods.id')
            ->join('tags', 'tags.id', '=', 'food_tag.tag_id')
            ->toBase()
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
