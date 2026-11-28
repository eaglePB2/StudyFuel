<?php

namespace App\Enums;

enum EmailCodePurpose: string
{
    case Verify = 'verify';
    case Reset = 'reset';
}
