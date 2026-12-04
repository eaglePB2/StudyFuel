<?php

namespace App\Policies;

use App\Models\User;

/** Admin accounts are managed by super admins only; nothing is ever deleted. */
class AdminPolicy
{
    public function viewAny(User $actor): bool
    {
        return $this->superAdmin($actor);
    }

    public function view(User $actor): bool
    {
        return $this->superAdmin($actor);
    }

    public function create(User $actor): bool
    {
        return $this->superAdmin($actor);
    }

    public function update(User $actor): bool
    {
        return $this->superAdmin($actor);
    }

    /** Resend invite, send reset, deactivate, reactivate. */
    public function manage(User $actor): bool
    {
        return $this->superAdmin($actor);
    }

    /** CSV export of the whole table. */
    public function export(User $actor): bool
    {
        return $this->superAdmin($actor);
    }

    public function delete(): bool
    {
        return false;
    }

    public function deleteAny(): bool
    {
        return false;
    }

    private function superAdmin(User $actor): bool
    {
        return (bool) $actor->is_super_admin;
    }
}
