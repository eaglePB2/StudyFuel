<?php

namespace App\Policies;

use App\Models\User;

/** The FAQ is the admins' own content: every admin can create, edit, reorder and delete it. */
class FaqPolicy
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

    public function delete(User $actor): bool
    {
        return true;
    }

    public function deleteAny(): bool
    {
        return false;
    }
}
