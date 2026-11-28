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
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

class PasswordResetController extends Controller
{
    public function forgot(ForgotPasswordRequest $request, EmailCodes $codes): JsonResponse
    {
        $user = $this->activeUser($request->validated('email'));

        if ($user) {
            $codes->send($user, EmailCodePurpose::Reset);
        }

        // Same answer whether or not the account exists: no account enumeration.
        return response()->json(['message' => 'If that email has an account, a reset code has been sent.'], 202);
    }

    public function reset(ResetPasswordRequest $request, EmailCodes $codes): Response
    {
        $user = $this->activeUser($request->validated('email'))
            ?? throw new ApiException(ApiError::InvalidCode);

        $codes->consume($user, EmailCodePurpose::Reset, $request->validated('code'));

        $user->forceFill(['password' => $request->validated('password')]);
        if (! $user->hasVerifiedEmail()) { // receiving the code proves inbox control
            $user->markEmailAsVerified();
        }
        $user->save();
        $user->tokens()->delete();

        return response()->noContent();
    }

    private function activeUser(string $email): ?User
    {
        return User::where('email', $email)->whereNull('deactivated_at')->first();
    }
}
