<?php

namespace App\Filament\Resources\FaqCategories;

use App\Filament\Resources\FaqCategories\Pages\ManageFaqCategories;
use App\Filament\Support\FaqActions;
use App\Models\FaqCategory;
use BackedEnum;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

/** FAQ sections, in the order the app shows them. */
class FaqCategoryResource extends Resource
{
    protected static ?string $model = FaqCategory::class;

    protected static ?string $modelLabel = 'FAQ category';

    protected static ?string $pluralModelLabel = 'FAQ categories';

    protected static bool $hasTitleCaseModelLabel = false;

    protected static string|UnitEnum|null $navigationGroup = 'Catalogue';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-rectangle-stack';

    protected static ?int $navigationSort = 5;

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            TextInput::make('name')->required()->trim()->maxLength(60)->unique(ignoreRecord: true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn ($query) => $query->withCount('entries'))
            ->columns([
                TextColumn::make('position')->label('Order'),
                TextColumn::make('name'),
                TextColumn::make('entries_count')->label('Entries'),
            ])
            ->defaultSort('position')
            ->recordActions(FaqActions::row())
            ->headerActions([FaqActions::create(FaqCategory::class)]);
    }

    public static function getPages(): array
    {
        return ['index' => ManageFaqCategories::route('/')];
    }
}
