<?php

namespace App\Http\Controllers\Browse;

use App\Enums\ApiError;
use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Resources\ReviewResource;
use App\Models\Food;
use App\Models\FoodRating;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class ReviewController extends Controller
{
    /** Commented, visible ratings of a food the caller may see (same rule as food detail). */
    public function index(int $id): AnonymousResourceCollection
    {
        Food::visibleToStudents()->whereKey($id)->exists() || throw new ApiException(ApiError::NotFound);

        return ReviewResource::collection(
            FoodRating::query()
                ->where('food_id', $id)->whereNull('hidden_at')->whereNotNull('comment')
                ->with('user:id,name')
                ->orderByDesc('updated_at')->orderByDesc('id')
                ->paginate(10),
        );
    }
}
