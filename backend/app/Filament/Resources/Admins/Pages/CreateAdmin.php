<?php

namespace App\Filament\Resources\Admins\Pages;

use App\Enums\Role;
use App\Filament\Resources\Admins\AdminResource;
use App\Models\Accounts\Admin;
use App\Services\Admin\Accounts;
use Filament\Resources\Pages\CreateRecord;
use Illuminate\Database\Eloquent\Model;

class CreateAdmin extends CreateRecord
{
    protected static string $resource = AdminResource::class;

    protected function handleRecordCreation(array $data): Model
    {
        return Admin::findOrFail(app(Accounts::class)->create(Role::Admin, $data)->id);
    }

    protected function getCreatedNotificationTitle(): ?string
    {
        return 'Admin created, invite sent';
    }
}
