<?php

namespace App\Http\Controllers\Partner;

use App\Http\Controllers\Controller;
use App\Http\Requests\Partner\FoodIndexRequest;
use App\Models\Tag;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** Tag suggestions for the stall's tag input (docs/api/partner-menu-v1.md). */
class PartnerTagController extends Controller
{
    public function __invoke(Request $request): JsonResponse
    {
        $q = $request->validate(['q' => FoodIndexRequest::qRules()])['q'] ?? '';
        $prefix = Tag::normalise($q);

        $tags = Tag::query()
            ->where('name', 'ilike', addcslashes($prefix, '\\%_').'%')
            // "Visible" as in Browse: an active food of an active shop (deleted foods are scoped out).
            ->withCount(['foods as food_count' => fn ($f) => $f->where('is_active', true)->whereHas('merchant', fn ($m) => $m->where('is_active', true))])
            ->orderByDesc('food_count')->orderBy('name')->limit(10)->get();

        return response()->json(['data' => $tags->map(fn (Tag $t) => [
            'name' => $t->name, 'slug' => $t->slug, 'food_count' => $t->food_count,
        ])->all()]);
    }
}
