<?php

namespace App\Filament\Resources\Tags;

use App\Filament\Resources\Tags\Pages\ListTags;
use App\Filament\Support\AccountActions;
use App\Models\Tag;
use App\Services\Admin\Tags;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use UnitEnum;

/** Tag cleanup: rename, merge, delete. Tags are created by partners typing them, never here. */
class TagResource extends Resource
{
    protected static ?string $model = Tag::class;

    protected static string|UnitEnum|null $navigationGroup = 'Catalogue';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-tag';

    protected static ?int $navigationSort = 3;

    protected static ?string $recordTitleAttribute = 'name';

    public static function getEloquentQuery(): Builder
    {
        // All foods using the tag, removed ones too: that is what a delete or merge touches.
        return parent::getEloquentQuery()->withCount(['foods as foods_count' => fn ($q) => $q->withTrashed()]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('slug'),
                TextColumn::make('foods_count')->label('Foods')->sortable(),
            ])
            ->defaultSort('name')
            ->recordActions([
                Action::make('rename')->label('Rename')->icon('heroicon-o-pencil-square')->authorize('manage')
                    ->fillForm(fn (Tag $record) => ['name' => $record->name])
                    ->schema([TextInput::make('name')->required()->maxLength(24)->helperText('Lowercase letters and digits, single spaces, 2 to 24 characters.')])
                    ->action(function (Tag $record, array $data, Action $action) {
                        AccountActions::guard(fn () => app(Tags::class)->rename($record, $data['name']));
                        $action->successNotificationTitle('Renamed')->success();
                    }),
                Action::make('merge')->label('Merge into')->icon('heroicon-o-arrows-pointing-in')->authorize('manage')
                    ->modalDescription(fn (Tag $record) => "Every food tagged \"{$record->name}\" gets the tag you pick, then \"{$record->name}\" is deleted.")
                    ->schema([
                        Select::make('target')->label('Merge into')->required()->searchable()
                            ->options(fn (Tag $record) => Tag::query()->whereKeyNot($record->id)->orderBy('name')->pluck('name', 'id')->all()),
                    ])
                    ->action(function (Tag $record, array $data, Action $action) {
                        AccountActions::guard(function () use ($record, $data, $action) {
                            $moved = app(Tags::class)->merge($record, Tag::findOrFail($data['target']));
                            $action->successNotificationTitle("Merged, {$moved} foods moved")->success();
                        });
                    }),
                Action::make('delete')->label('Delete')->icon('heroicon-o-trash')->color('danger')->authorize('manage')
                    ->requiresConfirmation()
                    ->modalDescription(fn (Tag $record) => "\"{$record->name}\" is used by {$record->foods_count} foods. They lose the tag.")
                    ->action(function (Tag $record, Action $action) {
                        AccountActions::guard(fn () => app(Tags::class)->delete($record));
                        $action->successNotificationTitle('Deleted')->success();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => ListTags::route('/')];
    }
}
