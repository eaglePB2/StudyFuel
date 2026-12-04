<?php

namespace App\Filament\Resources\Partners\Pages;

use App\Enums\Role;
use App\Filament\Resources\Partners\PartnerResource;
use App\Models\Accounts\Partner;
use App\Services\Admin\Accounts;
use Filament\Resources\Pages\CreateRecord;
use Illuminate\Database\Eloquent\Model;

class CreatePartner extends CreateRecord
{
    protected static string $resource = PartnerResource::class;

    protected function handleRecordCreation(array $data): Model
    {
        $user = app(Accounts::class)->create(Role::Merchant, $data, PartnerResource::shopColumns($data)); // account and shop in one transaction

        return Partner::findOrFail($user->id);
    }

    protected function getCreatedNotificationTitle(): ?string
    {
        return 'Partner created, invite sent';
    }
}
