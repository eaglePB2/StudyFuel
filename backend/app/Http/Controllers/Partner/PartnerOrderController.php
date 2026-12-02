<?php

namespace App\Http\Controllers\Partner;

use App\Enums\ApiError;
use App\Enums\OrderStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Orders\OrderIndexRequest;
use App\Http\Requests\Partner\HandoverRequest;
use App\Http\Resources\PartnerOrderResource;
use App\Models\Order;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use LogicException;

/** docs/api/partner-orders-v1.md. Every query is scoped to the caller's shop and to orders that were paid. */
class PartnerOrderController extends Controller
{
    /** `active` (oldest paid first: what to cook next) or `history` (latest handed over first). */
    public function index(OrderIndexRequest $request): AnonymousResourceCollection
    {
        $orders = $this->orders($request)->with('user:id,name', 'items');

        $orders = $request->validated('scope') === 'active'
            ? $orders->whereIn('status', OrderStatus::active())->orderBy('paid_at')->orderBy('id')
            : $orders->where('status', OrderStatus::Collected)->orderByDesc('collected_at')->orderByDesc('id');

        return PartnerOrderResource::collection($orders->paginate(20)->withQueryString());
    }

    public function show(Request $request, int $id): PartnerOrderResource
    {
        return new PartnerOrderResource($this->orders($request)->with('user:id,name', 'items')->findOrFail($id));
    }

    /** Body `status`: preparing or ready. Anything else (collected, junk, an array) is 422 invalid_transition, after the 404 check. */
    public function advance(Request $request, int $id): JsonResponse|PartnerOrderResource
    {
        $status = $request->input('status');
        $to = is_string($status) ? OrderStatus::tryFrom($status) : null;

        try {
            $order = Order::advanceLocked(
                $this->orders($request)->whereKey($id),
                in_array($to, [OrderStatus::Preparing, OrderStatus::Ready], true) ? $to : null,
            );
        } catch (LogicException) {
            return ApiError::InvalidTransition->response();
        }

        return new PartnerOrderResource($order->load('user:id,name', 'items'));
    }

    /** Marks an order collected by pickup token or code, found only among this shop's orders. */
    public function handover(HandoverRequest $request): PartnerOrderResource
    {
        $column = $request->validated('code') !== null ? 'code' : 'pickup_token';
        $scope = $this->orders($request)->where($column, $request->validated($column));

        // The check runs under the lock, so of two simultaneous handovers the second sees `collected`.
        $order = Order::advanceLocked($scope, OrderStatus::Collected, function (Order $order) {
            if ($order->status === OrderStatus::Collected) {
                $order->load('user:id,name', 'items');

                throw new HttpResponseException(ApiError::AlreadyCollected->response(
                    ['order' => (new PartnerOrderResource($order))->resolve()],
                ));
            }
        });

        return new PartnerOrderResource($order->load('user:id,name', 'items'));
    }

    /** @return Builder<Order> This shop's paid-or-later orders. */
    private function orders(Request $request): Builder
    {
        return Order::query()
            ->where('merchant_id', $request->user()->merchant->id)
            ->whereIn('status', OrderStatus::chain());
    }
}
