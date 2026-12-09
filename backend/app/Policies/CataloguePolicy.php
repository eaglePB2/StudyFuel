<?php

namespace App\Policies;

use App\Models\User;

/** Shops, foods, reviews, tags and orders: every admin can look and moderate, nobody edits or deletes the rows themselves (the partner's content is theirs). */
class CataloguePolicy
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

    /** Hide, restore, list again, tag rename, merge and delete, order refund (their own audited actions, not row edits). */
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
