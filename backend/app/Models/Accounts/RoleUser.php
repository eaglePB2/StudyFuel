<?php

namespace App\Models\Accounts;

use App\Enums\Role;
use App\Models\User;

/**
 * A `users` row seen through one role, so each Filament resource gets its own model and policy.
 * It still morphs as User (Sanctum tokens, audit subjects).
 */
abstract class RoleUser extends User
{
    protected $table = 'users';

    abstract protected static function role(): Role;

    protected static function booted(): void
    {
        static::addGlobalScope('role', fn ($query) => $query->where('role', static::role()));
    }

    /** A non-numeric id in the URL (`/students/create`) is a 404, not a Postgres cast error. */
    public function resolveRouteBindingQuery($query, $value, $field = null)
    {
        return $field === null && ! ctype_digit((string) $value) ? $query->whereRaw('false') : parent::resolveRouteBindingQuery($query, $value, $field);
    }

    public function getMorphClass(): string
    {
        return User::class;
    }
}
