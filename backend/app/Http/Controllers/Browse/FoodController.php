<?php

namespace App\Http\Controllers\Browse;

use App\Enums\ApiError;
use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Requests\Browse\FoodIndexRequest;
use App\Http\Resources\FoodResource;
use App\Http\Resources\FoodSummaryResource;
use App\Models\Food;
use App\Support\MerchantBrowse;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class FoodController extends Controller
{
    public function index(FoodIndexRequest $request): AnonymousResourceCollection
    {
        $q = trim(preg_replace('/[\t\r\n]/', ' ', (string) $request->validated('q')));
        $slugs = $request->validated('tags');
        $merchantId = $request->validated('merchant_id');

        $foods = Food::visibleToStudents()->with('merchant:id,name');

        if ($q !== '') {
            // Case-insensitive substring; escape LIKE wildcards (and the escape char) so they match literally.
            $like = '%'.addcslashes($q, '\\%_').'%';
            $foods->where(fn (Builder $w) => $w
                ->where('foods.name', 'ilike', $like)
                ->orWhereHas('merchant', fn (Builder $m) => $m->where('name', 'ilike', $like)));
        }

        if (! empty($slugs)) {
            // Any-match on tag slug. Unknown slugs match nothing and are thereby ignored, but the filter
            // still applies: if every given slug is unknown, the result is empty (not "unfiltered").
            $foods->whereHas('tags', fn (Builder $t) => $t->whereIn('slug', $slugs));
        }

        if ($merchantId !== null) {
            $foods->where('foods.merchant_id', $merchantId);
        }

        match ($request->validated('sort') ?? 'popular') {
            'name' => $foods->orderByRaw('lower(foods.name)'),
            'price' => $foods->orderBy('foods.price_sen')->orderByRaw('lower(foods.name)'),
            default => $foods->orderByDesc('foods.rating_average')->orderByDesc('foods.rating_count')->orderByRaw('lower(foods.name)'),
        };
        $foods->orderBy('foods.id');

        return FoodSummaryResource::collection(
            $foods->paginate((int) ($request->validated('per_page') ?? 20))->withQueryString(),
        );
    }

    public function show(int $id): FoodResource
    {
        $food = Food::visibleToStudents()->with(['merchant', 'tags'])->find($id)
            ?? throw new ApiException(ApiError::NotFound);

        MerchantBrowse::prepare($food->merchant->newCollection([$food->merchant]));

        return new FoodResource($food);
    }
}
