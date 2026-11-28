<?php

namespace App\Exceptions;

use App\Enums\ApiError;
use Illuminate\Http\JsonResponse;
use RuntimeException;

class ApiException extends RuntimeException
{
    public function __construct(public readonly ApiError $error)
    {
        parent::__construct($error->message());
    }

    public function render(): JsonResponse
    {
        return $this->error->response();
    }
}
