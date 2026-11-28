<?php

namespace App\Http\Controllers\Auth;

use App\Enums\ApiError;
use App\Enums\Role;
use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Requests\Auth\RegisterRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Auth\Events\Registered;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function register(RegisterRequest $request): JsonResponse
    {
        $user = new User($request->safe()->only(['name', 'email', 'phone', 'password']));
        $user->forceFill(['role' => Role::Student])->save();

        event(new Registered($user)); // sends the verify code (User::sendEmailVerificationNotification)

        return $this->session($user, $request->validated('device_name'), 201);
    }

    public function login(LoginRequest $request): JsonResponse
    {
        $user = User::where('email', $request->validated('email'))->first();

        // Check a hash even when the user is missing, so both failures cost the same.
        $hash = $user?->password ?? Hash::make('x');
        if (! Hash::check($request->validated('password'), $hash) || ! $user) {
            throw new ApiException(ApiError::InvalidCredentials);
        }
        if ($user->deactivated_at) {
            throw new ApiException(ApiError::AccountDeactivated);
        }

        return $this->session($user, $request->validated('device_name'));
    }

    public function logout(Request $request): Response
    {
        $request->user()->currentAccessToken()->delete();

        return response()->noContent();
    }

    public function me(Request $request): JsonResponse
    {
        return response()->json(['user' => new UserResource($request->user())]);
    }

    private function session(User $user, string $deviceName, int $status = 200): JsonResponse
    {
        return response()->json([
            'token' => $user->createToken($deviceName)->plainTextToken,
            'user' => new UserResource($user),
        ], $status);
    }
}
