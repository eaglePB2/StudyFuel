<?php

namespace App\Http\Controllers\Profile;

use App\Enums\OrderStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Profile\ChangePasswordRequest;
use App\Http\Requests\Profile\UpdateProfileRequest;
use App\Http\Resources\UserResource;
use App\Models\Order;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class ProfileController extends Controller
{
    public function update(UpdateProfileRequest $request): JsonResponse
    {
        $user = $request->user();
        $user->update($request->validated());

        return response()->json(['user' => new UserResource($user)]);
    }

    public function password(ChangePasswordRequest $request): Response
    {
        $user = $request->user();
        $user->update(['password' => $request->validated('password')]);
        $user->tokens()->whereKeyNot($user->currentAccessToken()->id)->delete();

        return response()->noContent();
    }

    public function stats(Request $request): JsonResponse
    {
        $user = $request->user();

        return response()->json(['data' => [
            'orders_collected' => Order::where('user_id', $user->id)->where('status', OrderStatus::Collected)->count(),
            'member_since' => $user->created_at->setTimezone(config('studyfuel.timezone'))->toIso8601String(),
        ]]);
    }
}
