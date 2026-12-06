<?php

namespace App\Models\Accounts;

use App\Enums\Role;

class Admin extends RoleUser
{
    protected static function role(): Role
    {
        return Role::Admin;
    }
}
