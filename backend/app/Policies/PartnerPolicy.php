<?php

namespace App\Policies;

use App\Models\User;

/** Every admin may manage partners; nothing is ever deleted (orders reference users and shops). */
class PartnerPolicy
{
    public function viewAny(User $actor): bool
    {
        return true;
    }

    public function view(User $actor): bool
    {
        return true;
    }

    public function create(User $actor): bool
    {
        return true;
    }

    public function update(User $actor): bool
    {
        return true;
    }

    /** Resend invite, send reset, deactivate, reactivate. */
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
