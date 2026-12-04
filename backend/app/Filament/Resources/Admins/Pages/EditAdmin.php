<?php

namespace App\Filament\Resources\Admins\Pages;

use App\Filament\Resources\Admins\AdminResource;
use App\Filament\Support\AccountActions;
use App\Services\Admin\Accounts;
use Filament\Resources\Pages\EditRecord;
use Illuminate\Database\Eloquent\Model;

class EditAdmin extends EditRecord
{
    protected static string $resource = AdminResource::class;

    protected function handleRecordUpdate(Model $record, array $data): Model
    {
        AccountActions::guard(fn () => app(Accounts::class)->update($record, $data));

        return $record->refresh();
    }
}
