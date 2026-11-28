<?php

namespace App\Http\Controllers\Browse;

use App\Enums\ApiError;
use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Resources\MerchantResource;
use App\Http\Resources\MerchantSummaryResource;
use App\Models\Merchant;
use App\Support\MerchantBrowse;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class MerchantController extends Controller
{
    /** Visible merchants, open now first, then name (case-insensitive). Not paginated. */
    public function index(): AnonymousResourceCollection
    {
        $merchants = MerchantBrowse::prepare(
            Merchant::query()->where('is_active', true)->orderByRaw('lower(name)')->orderBy('id')->get(),
        );

        // sortBy is stable: the name order from SQL is kept within each group.
        return MerchantSummaryResource::collection(
            $merchants->sortBy(fn (Merchant $m) => $m->getAttribute('is_open_now') ? 0 : 1)->values(),
        );
    }

    public function show(int $id): MerchantResource
    {
        $merchant = Merchant::query()->where('is_active', true)->find($id)
            ?? throw new ApiException(ApiError::NotFound);

        MerchantBrowse::prepare($merchant->newCollection([$merchant]));

        return new MerchantResource($merchant);
    }
}
