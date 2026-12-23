<?php

namespace App\Enums;

enum PaymentStatus: string
{
    case Created = 'created';
    case Captured = 'captured';
    case Refunded = 'refunded';
}
