<?php

namespace App\Payments;

use App\Enums\ApiError;
use Illuminate\Http\JsonResponse;
use RuntimeException;

/** The provider could not be reached or answered something unexpected: 502, nothing is saved, retry is safe. */
class PaymentGatewayException extends RuntimeException
{
    public function render(): JsonResponse
    {
        return ApiError::PaymentGatewayError->response();
    }
}
