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
use App\Support\DummyHash;
use Illuminate\Auth\Events\Registered;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function register(RegisterRequest $request): JsonResponse
    {
        // Atomic: the code row and the account commit together; the queued mail is sent only after the commit.
        try {
            return DB::transaction(function () use ($request) {
                $user = new User($request->safe()->only(['name', 'email', 'phone', 'password']));
                $user->forceFill(['role' => Role::Student])->save();

                event(new Registered($user)); // sends the verify code (User::sendEmailVerificationNotification)

                return $this->session($user, $request->validated('device_name'), 201);
            });
        } catch (UniqueConstraintViolationException $e) {
            // A concurrent register won the race between the `unique` rule and the insert: answer like the rule does.
            throw_unless(str_contains($e->getMessage(), 'users_email_unique'), $e);
            throw ValidationException::withMessages(['email' => trans('validation.unique', ['attribute' => 'email'])]);
        }
    }

    public function login(LoginRequest $request): JsonResponse
    {
        $user = User::where('email', $request->validated('email'))->first();

        // Exactly one hash check on every path, so unknown and wrong-password cost the same.
        if (! $user) {
            DummyHash::check($request->validated('password'));
            throw new ApiException(ApiError::InvalidCredentials);
        }
        if (! Hash::check($request->validated('password'), $user->password)) {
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
