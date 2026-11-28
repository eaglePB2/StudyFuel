<?php

namespace App\Http\Controllers\Auth;

use App\Enums\ApiError;
use App\Enums\EmailCodePurpose;
use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\ForgotPasswordRequest;
use App\Http\Requests\Auth\ResetPasswordRequest;
use App\Models\User;
use App\Services\EmailCodes;
use App\Support\DummyHash;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\DB;

class PasswordResetController extends Controller
{
    public function forgot(ForgotPasswordRequest $request, EmailCodes $codes): JsonResponse
    {
        $email = $request->validated('email');

        // Lookup, hashing and mail all run after the response, so the request path is the same for
        // every email (no timing difference between existing and unknown accounts).
        defer(function () use ($email, $codes) {
            if ($user = $this->activeUser($email)) {
                $codes->send($user, EmailCodePurpose::Reset);
            }
        });

        return response()->json(['message' => 'If that email has an account, a reset code has been sent.'], 202);
    }

    public function reset(ResetPasswordRequest $request, EmailCodes $codes): Response
    {
        $user = $this->activeUser($request->validated('email'));

        // Every failure on this guest route is the same `invalid_code` (unknown account, wrong, expired or
        // burned code), so the response never tells an attacker whether the account exists.
        $error = $user ? DB::transaction(function () use ($user, $request, $codes): ?ApiError {
            if ($codes->consume($user, EmailCodePurpose::Reset, $request->validated('code'))) {
                return ApiError::InvalidCode;
            }

            $user->forceFill(['password' => $request->validated('password')]);
            if (! $user->hasVerifiedEmail()) { // receiving the code proves inbox control
                $user->markEmailAsVerified();
            }
            $user->save();
            $user->tokens()->delete();

            return null;
        }) : $this->unknownAccount($request->validated('code'));

        if ($error) {
            throw new ApiException($error);
        }

        return response()->noContent();
    }

    private function unknownAccount(string $code): ApiError
    {
        DummyHash::check($code); // same hash cost as a real wrong code

        return ApiError::InvalidCode;
    }

    private function activeUser(string $email): ?User
    {
        return User::where('email', $email)->whereNull('deactivated_at')->first();
    }
}
