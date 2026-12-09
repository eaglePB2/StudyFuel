<?php

namespace App\Payments;

final readonly class RefundResult
{
    /** @param string|null $error  safe to show an admin: never a secret, token or raw provider response */
    public function __construct(
        public bool $ok,
        public ?string $refundId = null,
        public ?string $providerStatus = null, // COMPLETED or PENDING when ok
        public ?string $error = null,
    ) {}
}
