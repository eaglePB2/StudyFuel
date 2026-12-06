<?php

namespace App\Filament\Resources\Partners\Pages;

use App\Filament\Resources\Partners\PartnerResource;
use App\Filament\Support\AccountActions;
use App\Services\Admin\Accounts;
use Filament\Resources\Pages\EditRecord;
use Illuminate\Database\Eloquent\Model;

class EditPartner extends EditRecord
{
    protected static string $resource = PartnerResource::class;

    protected function mutateFormDataBeforeFill(array $data): array
    {
        $shop = $this->getRecord()->merchant;

        foreach (PartnerResource::SHOP_FIELDS as $field => $column) {
            $data[$field] = $shop?->{$column};
        }

        return $data;
    }

    protected function handleRecordUpdate(Model $record, array $data): Model
    {
        AccountActions::guard(fn () => app(Accounts::class)->update($record, $data, PartnerResource::shopColumns($data)));

        return $record->refresh();
    }
}
