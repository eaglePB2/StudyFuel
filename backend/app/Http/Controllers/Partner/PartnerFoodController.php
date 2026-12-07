<?php

namespace App\Http\Controllers\Partner;

use App\Http\Controllers\Controller;
use App\Http\Requests\Partner\FoodImageRequest;
use App\Http\Requests\Partner\FoodIndexRequest;
use App\Http\Requests\Partner\FoodRequest;
use App\Http\Resources\PartnerFoodResource;
use App\Models\Food;
use App\Models\Tag;
use App\Services\ImageService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Http\Response;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/** docs/api/partner-menu-v1.md. Every query goes through the caller's shop, so another shop's food is a 404. */
class PartnerFoodController extends Controller
{
    private const IMAGE_SIZE = 800;

    public function index(FoodIndexRequest $request): AnonymousResourceCollection
    {
        $shop = $request->user()->merchant;
        $low = config('studyfuel.low_stock_threshold');
        $foods = $shop->foods()->with('tags');

        match ($request->validated('filter')) {
            'on' => $foods->onMenu(), // admin-hidden counts as off, whatever the stall's switch says
            'off' => $foods->whereNot(fn ($f) => $f->onMenu()),
            'low_stock' => $foods->where('stock', '<=', $low),
            default => null,
        };

        if (($q = $request->validated('q')) !== null) {
            // Case-insensitive substring; escape LIKE wildcards (and the escape char) so they match literally.
            $foods->where('name', 'ilike', '%'.addcslashes($q, '\\%_').'%');
        }

        // One aggregate over all the shop's foods, ignoring q and filter.
        $counts = $shop->foods()->toBase()->selectRaw(
            'count(*) as "all", count(*) filter (where is_active and admin_hidden_at is null) as "on", count(*) filter (where not (is_active and admin_hidden_at is null)) as "off", count(*) filter (where stock <= ?) as low_stock',
            [$low],
        )->first();

        return PartnerFoodResource::collection($foods->orderByRaw('lower(name)')->orderBy('id')->limit(500)->get())
            ->additional(['meta' => [
                'counts' => array_map('intval', (array) $counts),
                'low_stock_threshold' => $low,
            ]]);
    }

    public function show(Request $request, int $id): PartnerFoodResource
    {
        return new PartnerFoodResource($this->food($request, $id));
    }

    public function store(FoodRequest $request): JsonResponse
    {
        $food = DB::transaction(function () use ($request) {
            $food = $request->user()->merchant->foods()->create(Arr::except($request->validated(), 'tags') + ['is_active' => true]);
            $this->syncTags($food, $request->tagNames());

            return $food;
        });

        return (new PartnerFoodResource($food->refresh()->load('tags')))->response()->setStatusCode(201);
    }

    public function update(FoodRequest $request, int $id): PartnerFoodResource
    {
        $food = $this->food($request, $id);

        DB::transaction(function () use ($request, $food) {
            $food->update(Arr::except($request->validated(), 'tags'));
            $request->has('tags') && $this->syncTags($food, $request->tagNames());
        });

        return new PartnerFoodResource($food->load('tags'));
    }

    public function destroy(Request $request, int $id): Response
    {
        $food = $this->food($request, $id);
        $food->image_path && Storage::disk('local')->delete($food->image_path);
        $food->update(['image_path' => null]);
        $food->delete();

        return response()->noContent();
    }

    public function storeImage(FoodImageRequest $request, int $id): PartnerFoodResource
    {
        $food = $this->food($request, $id);
        $path = 'foods/'.Str::uuid().'.jpg';

        Storage::disk('local')->put($path, ImageService::squareJpeg($request->file('image')->getContent(), self::IMAGE_SIZE, 'image'));
        $old = $food->image_path;
        $food->update(['image_path' => $path]);
        $old && Storage::disk('local')->delete($old);

        return new PartnerFoodResource($food);
    }

    public function destroyImage(Request $request, int $id): PartnerFoodResource
    {
        $food = $this->food($request, $id);

        if ($food->image_path) {
            Storage::disk('local')->delete($food->image_path);
            $food->update(['image_path' => null]);
        }

        return new PartnerFoodResource($food);
    }

    private function food(Request $request, int $id): Food
    {
        return $request->user()->merchant->foods()->with('tags')->findOrFail($id);
    }

    /** @param  list<string>  $names  normalised and distinct */
    private function syncTags(Food $food, array $names): void
    {
        $food->tags()->sync(array_map(
            fn (string $name) => Tag::firstOrCreate(['slug' => Str::slug($name)], ['name' => $name])->id,
            $names,
        ));
    }
}
