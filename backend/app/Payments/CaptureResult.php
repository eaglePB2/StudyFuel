<?php

namespace App\Payments;

final readonly class CaptureResult
{
    /** @param  array<string, mixed>  $payload  provider response, stored on the payment */
    public function __construct(
        public bool $captured, // false = declined / not approved
        public array $payload = [],
        public ?string $captureId = null, // needed later to refund
    ) {}
}
