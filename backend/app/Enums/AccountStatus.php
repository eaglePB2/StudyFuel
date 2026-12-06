<?php

namespace App\Enums;

enum AccountStatus: string
{
    case Invited = 'invited';
    case Active = 'active';
    case Deactivated = 'deactivated';

    public function label(): string
    {
        return ucfirst($this->value);
    }
}
