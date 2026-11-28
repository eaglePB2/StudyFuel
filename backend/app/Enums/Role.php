<?php

namespace App\Enums;

enum Role: string
{
    case Student = 'student';
    case Merchant = 'merchant';
    case Admin = 'admin';
}
