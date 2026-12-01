<?php

namespace App\Payments;

final readonly class GatewayOrder
{
    /** @param  array<string, mixed>  $payload  provider response, stored on the payment */
    public function __construct(
        public string $providerOrderId,
        public string $approveUrl,
        public array $payload = [],
    ) {}
}
