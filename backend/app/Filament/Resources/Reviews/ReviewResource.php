<?php

namespace App\Filament\Resources\Reviews;

use App\Filament\Resources\Reviews\Pages\ListReviews;
use App\Filament\Support\ModerationActions;
use App\Models\FoodRating;
use App\Models\Merchant;
use BackedEnum;
use Filament\Actions\ViewAction;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use UnitEnum;

/** Student reviews of foods: look, hide, unhide. The reviewer shows as reviewerName(), never the email. */
class ReviewResource extends Resource
{
    protected static ?string $model = FoodRating::class;

    protected static ?string $modelLabel = 'review';

    protected static string|UnitEnum|null $navigationGroup = 'Catalogue';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-star';

    protected static ?int $navigationSort = 4;

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->with(['user:id,name', 'food.merchant:id,name']);
    }

    public static function status(FoodRating $review): string
    {
        return $review->hidden_at === null ? 'Visible' : 'Hidden';
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('stars')->formatStateUsing(fn (int $state) => "{$state} of 5")->sortable(),
                TextColumn::make('comment')->limit(120)->searchable()->placeholder('No comment'),
                TextColumn::make('reviewer')->state(fn (FoodRating $r) => $r->user->reviewerName()),
                TextColumn::make('food.name')->label('Food'),
                TextColumn::make('shop')->state(fn (FoodRating $r) => $r->food->merchant->name),
                TextColumn::make('status')->state(fn (FoodRating $r) => self::status($r))->badge()
                    ->color(fn (string $state) => $state === 'Visible' ? 'success' : 'gray'),
                TextColumn::make('created_at')->label('Created')->dateTime()->sortable(),
            ])
            ->defaultSort('created_at', 'desc')
            ->filters([
                SelectFilter::make('stars')->options(array_combine(range(1, 5), range(1, 5))),
                SelectFilter::make('status')->options(['Visible' => 'Visible', 'Hidden' => 'Hidden'])
                    ->query(fn (Builder $query, array $data) => match ($data['value'] ?? null) {
                        'Visible' => $query->whereNull('hidden_at'),
                        'Hidden' => $query->whereNotNull('hidden_at'),
                        default => $query,
                    }),
                SelectFilter::make('shop')->options(fn () => Merchant::query()->orderBy('name')->pluck('name', 'id')->all())->searchable()
                    ->query(fn (Builder $query, array $data) => $data['value'] ?? null
                        ? $query->whereHas('food', fn ($f) => $f->where('merchant_id', $data['value']))
                        : $query),
            ])
            ->recordActions([ViewAction::make(), ModerationActions::hide(), ModerationActions::restore('Unhide')]);
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make()->columns(2)->schema([
                TextEntry::make('stars')->formatStateUsing(fn (int $state) => "{$state} of 5"),
                TextEntry::make('status')->state(fn (FoodRating $r) => self::status($r)),
                TextEntry::make('reviewer')->state(fn (FoodRating $r) => $r->user->reviewerName()),
                TextEntry::make('created_at')->label('Created')->dateTime(),
                TextEntry::make('food.name')->label('Food'),
                TextEntry::make('shop')->state(fn (FoodRating $r) => $r->food->merchant->name),
                TextEntry::make('hidden_reason')->label('Reason hidden')->placeholder('Not hidden'),
                TextEntry::make('comment')->placeholder('No comment')->columnSpanFull(),
            ]),
        ]);
    }

    public static function getPages(): array
    {
        return ['index' => ListReviews::route('/')];
    }
}
