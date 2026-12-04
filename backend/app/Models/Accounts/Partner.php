<?php

namespace App\Models\Accounts;

use App\Enums\Role;

class Partner extends RoleUser
{
    protected static function role(): Role
    {
        return Role::Merchant;
    }
}
