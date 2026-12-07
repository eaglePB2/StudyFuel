<?php

namespace App\Filament\Resources\FaqEntries;

use App\Filament\Resources\FaqEntries\Pages\ManageFaqEntries;
use App\Filament\Support\FaqActions;
use App\Models\FaqCategory;
use App\Models\FaqEntry;
use BackedEnum;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use UnitEnum;

/** The questions students see, per category, in order. Unpublished entries are kept but not served. */
class FaqEntryResource extends Resource
{
    protected static ?string $model = FaqEntry::class;

    protected static ?string $modelLabel = 'FAQ entry';

    protected static ?string $pluralModelLabel = 'FAQ';

    protected static bool $hasTitleCaseModelLabel = false;

    protected static string|UnitEnum|null $navigationGroup = 'Catalogue';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-question-mark-circle';

    protected static ?int $navigationSort = 6;

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Select::make('faq_category_id')->label('Category')->required()
                ->options(fn () => FaqCategory::query()->orderBy('position')->pluck('name', 'id')->all()),
            TextInput::make('question')->required()->trim()->maxLength(200),
            Textarea::make('answer')->required()->maxLength(2000)->helperText('Plain text.'),
            Toggle::make('is_published')->label('Published')->default(true),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->with('category:id,name')
                ->orderBy(FaqCategory::query()->select('position')->whereColumn('faq_categories.id', 'faq_entries.faq_category_id'))
                ->orderBy('position')->orderBy('id'))
            ->columns([
                TextColumn::make('category.name')->label('Category'),
                TextColumn::make('position')->label('Order'),
                TextColumn::make('question')->searchable()->wrap(),
                IconColumn::make('is_published')->label('Published')->boolean(),
            ])
            ->filters([
                SelectFilter::make('faq_category_id')->label('Category')->options(fn () => FaqCategory::query()->orderBy('position')->pluck('name', 'id')->all()),
            ])
            ->recordActions(FaqActions::row())
            ->headerActions([FaqActions::create(FaqEntry::class)]);
    }

    public static function getPages(): array
    {
        return ['index' => ManageFaqEntries::route('/')];
    }
}
