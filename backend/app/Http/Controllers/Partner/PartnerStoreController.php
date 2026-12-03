<?php

namespace App\Http\Controllers\Partner;

use App\Http\Controllers\Controller;
use App\Http\Requests\Partner\FoodImageRequest;
use App\Http\Requests\Partner\StoreHoursRequest;
use App\Http\Requests\Partner\StorePauseRequest;
use App\Http\Requests\Partner\StoreRequest;
use App\Http\Resources\StoreResource;
use App\Models\Merchant;
use App\Services\ImageService;
use App\Support\MerchantBrowse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/** docs/api/partner-store-v1.md. Always acts on the caller's own shop; there is no id to guess. */
class PartnerStoreController extends Controller
{
    private const IMAGE_SIZE = 800;

    public function show(Request $request): StoreResource
    {
        return $this->respond($request->user()->merchant);
    }

    public function update(StoreRequest $request): StoreResource
    {
        $shop = $request->user()->merchant;
        $shop->update($request->validated());

        return $this->respond($shop);
    }

    public function updateHours(StoreHoursRequest $request): StoreResource
    {
        $shop = $request->user()->merchant;

        DB::transaction(function () use ($shop, $request) {
            $shop->hours()->delete();
            $shop->hours()->createMany($request->validated('hours'));
        });

        return $this->respond($shop);
    }

    public function storeImage(FoodImageRequest $request): StoreResource
    {
        $shop = $request->user()->merchant;
        $path = 'merchants/'.Str::uuid().'.jpg';

        Storage::disk('local')->put($path, ImageService::squareJpeg($request->file('image')->getContent(), self::IMAGE_SIZE, 'image'));
        $old = $shop->image_path;
        $shop->update(['image_path' => $path]);
        $old && Storage::disk('local')->delete($old);

        return $this->respond($shop);
    }

    public function destroyImage(Request $request): StoreResource
    {
        $shop = $request->user()->merchant;

        if ($shop->image_path) {
            Storage::disk('local')->delete($shop->image_path);
            $shop->update(['image_path' => null]);
        }

        return $this->respond($shop);
    }

    public function pause(StorePauseRequest $request): StoreResource
    {
        $shop = $request->user()->merchant;
        $minutes = $request->validated('minutes');
        $shop->forceFill(['paused_at' => now(), 'paused_until' => $minutes === null ? null : now()->addMinutes($minutes)])->save();

        return $this->respond($shop);
    }

    public function resume(Request $request): StoreResource
    {
        $shop = $request->user()->merchant;
        $shop->forceFill(['paused_at' => null, 'paused_until' => null])->save();

        return $this->respond($shop);
    }

    private function respond(Merchant $shop): StoreResource
    {
        $shop->load('hours');
        MerchantBrowse::prepare($shop->newCollection([$shop]));

        return new StoreResource($shop);
    }
}
