<?php

namespace App\Filament\Resources\FaqCategories\Pages;

use App\Filament\Resources\FaqCategories\FaqCategoryResource;
use Filament\Resources\Pages\ManageRecords;

class ManageFaqCategories extends ManageRecords
{
    protected static string $resource = FaqCategoryResource::class;
}
