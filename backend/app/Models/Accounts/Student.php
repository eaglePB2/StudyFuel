<?php

namespace App\Models\Accounts;

use App\Enums\Role;
use App\Models\Order;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Student extends RoleUser
{
    /** @return HasMany<Order, $this> */
    public function orders(): HasMany
    {
        return $this->hasMany(Order::class, 'user_id');
    }

    protected static function role(): Role
    {
        return Role::Student;
    }
}
