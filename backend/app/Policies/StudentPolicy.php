<?php

namespace App\Policies;

use App\Models\User;

/** Students self-register: admins can look, deactivate and reactivate, nothing else. */
class StudentPolicy
{
    public function viewAny(User $actor): bool
    {
        return true;
    }

    public function view(User $actor): bool
    {
        return true;
    }

    public function create(): bool
    {
        return false;
    }

    public function update(): bool
    {
        return false;
    }

    /** Deactivate, reactivate. */
    public function manage(User $actor): bool
    {
        return true;
    }

    public function export(User $actor): bool
    {
        return true;
    }

    public function delete(): bool
    {
        return false;
    }

    public function deleteAny(): bool
    {
        return false;
    }
}
