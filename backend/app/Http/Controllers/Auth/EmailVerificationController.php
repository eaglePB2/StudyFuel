<?php

namespace App\Http\Controllers\Auth;

use App\Enums\EmailCodePurpose;
use App\Exceptions\ApiException;
use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\VerifyEmailRequest;
use App\Http\Resources\UserResource;
use App\Services\EmailCodes;
use Illuminate\Auth\Events\Verified;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class EmailVerificationController extends Controller
{
    public function verify(VerifyEmailRequest $request, EmailCodes $codes): JsonResponse
    {
        $user = $request->user();

        if (! $user->hasVerifiedEmail()) {
            if ($error = $codes->consume($user, EmailCodePurpose::Verify, $request->validated('code'))) {
                throw new ApiException($error);
            }
            $user->markEmailAsVerified();
            event(new Verified($user));
        }

        return response()->json(['user' => new UserResource($user)]);
    }

    public function resend(Request $request): JsonResponse
    {
        $user = $request->user();

        if (! $user->hasVerifiedEmail()) {
            $user->sendEmailVerificationNotification();
        }

        return response()->json(['message' => 'If your email is not verified yet, a new code has been sent.'], 202);
    }
}
