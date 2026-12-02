<?php

namespace App\Http\Controllers\Partner;

use App\Enums\ApiError;
use App\Enums\OrderStatus;
use App\Enums\Role;
use App\Http\Controllers\Controller;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\User;
use App\Support\Email;
use App\Support\OrderCode;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/** Dev-only (docs/api/partner-orders-v1.md): a paid order at a shop for the demo student, so the app's integration test has one to advance. Routed only in local/testing. */
class DevDemoOrderController extends Controller
{
    private const DEMO_EMAIL = 'demo-student@studyfuel.test';

    public function __invoke(Request $request): JsonResponse
    {
        $email = Email::normalise($request->input('merchant_email'));
        if ($email === null || $email === '') {
            return $this->invalid('The merchant email field is required.');
        }

        $shop = Merchant::query()->whereHas('user', fn ($u) => $u->where('email', $email))->first();
        if ($shop === null) {
            return ApiError::NotFound->response();
        }

        // Same "visible" rule as browse: an active food of an active shop.
        $foods = $shop->is_active ? $shop->foods()->where('is_active', true)->orderBy('id')->limit(2)->get() : collect();
        if ($foods->isEmpty()) {
            return $this->invalid('The shop has no visible food.');
        }

        return DB::transaction(function () use ($shop, $foods) {
            $lines = $foods->values()->map(fn ($food, $i) => [
                'food_id' => $food->id, 'name' => $food->name, 'unit_price_sen' => $food->price_sen,
                'quantity' => $i + 1, 'line_total_sen' => $food->price_sen * ($i + 1),
            ]);
            $order = Order::query()->create([
                'code' => OrderCode::unique(),
                'user_id' => $this->demoStudent()->id,
                'merchant_id' => $shop->id,
                'status' => OrderStatus::Paid,
                'total_sen' => $lines->sum('line_total_sen'),
                'expires_at' => now()->addMinutes(config('studyfuel.order_ttl_minutes')),
                'paid_at' => now(),
                'pickup_token' => Order::newPickupToken(),
            ]);
            $order->items()->createMany($lines->all());

            return response()->json(['data' => ['id' => $order->id, 'code' => $order->code, 'pickup_token' => $order->pickup_token]], 201);
        });
    }

    private function demoStudent(): User
    {
        $student = User::query()->where('email', self::DEMO_EMAIL)->first();
        if ($student === null) {
            $student = new User(['name' => 'Demo Student', 'email' => self::DEMO_EMAIL]);
            $student->forceFill(['role' => Role::Student, 'email_verified_at' => now(), 'password' => Str::random(40)])->save();
        }

        return $student;
    }

    /** Laravel's validation-error shape, without the redirect a form post would get. */
    private function invalid(string $message): JsonResponse
    {
        return response()->json(['message' => $message, 'errors' => ['merchant_email' => [$message]]], 422);
    }
}
