<?php

namespace App\Filament\Resources\Foods;

use App\Filament\Resources\Foods\Pages\ListFoods;
use App\Filament\Support\ModerationActions;
use App\Models\Food;
use App\Models\FoodRating;
use App\Support\MerchantBrowse;
use BackedEnum;
use Filament\Actions\ViewAction;
use Filament\Infolists\Components\ImageEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\ImageColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use UnitEnum;

/** Foods of every shop: look, hide, restore. The menu itself belongs to the partner. */
class FoodResource extends Resource
{
    protected static ?string $model = Food::class;

    protected static ?string $modelLabel = 'food';

    protected static ?string $pluralModelLabel = 'foods';

    protected static ?string $slug = 'foods'; // "food" is its own plural, which would make the URL /foods/food

    protected static string|UnitEnum|null $navigationGroup = 'Catalogue';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-cake';

    protected static ?int $navigationSort = 2;

    protected static ?string $recordTitleAttribute = 'name';

    private const STATUSES = ['Visible', 'Off (partner)', 'Hidden by admin', 'Removed'];

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->withTrashed()->with('merchant:id,name'); // removed foods stay listed, as "Removed"
    }

    public static function status(Food $food): string
    {
        return match (true) {
            $food->trashed() => 'Removed',
            $food->admin_hidden_at !== null => 'Hidden by admin',
            ! $food->is_active => 'Off (partner)',
            default => 'Visible',
        };
    }

    public static function money(int $sen): string
    {
        return 'RM '.number_format($sen / 100, 2);
    }

    public static function rating(Food $food): string
    {
        return $food->rating_count > 0 ? "{$food->rating_average} ({$food->rating_count})" : 'No ratings';
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                ImageColumn::make('photo')->state(fn (Food $f) => MerchantBrowse::imageUrl($f->image_path))->square()->checkFileExistence(false)
                    // The img alt names Filament's click-to-view button (axe button-name); the blank default keeps an img when there is no photo.
                    ->defaultImageUrl('data:image/svg+xml,%3Csvg xmlns=%27http://www.w3.org/2000/svg%27/%3E')
                    ->extraImgAttributes(fn (Food $f) => ['alt' => $f->name]),
                TextColumn::make('name')->searchable()->sortable(),
                TextColumn::make('merchant.name')->label('Shop')->searchable(),
                TextColumn::make('price_sen')->label('Price')->formatStateUsing(fn (int $state) => self::money($state))->sortable(),
                TextColumn::make('stock')->sortable(),
                TextColumn::make('status')->state(fn (Food $f) => self::status($f))->badge()
                    ->color(fn (string $state) => $state === 'Visible' ? 'success' : 'gray'),
                TextColumn::make('rating')->state(fn (Food $f) => self::rating($f)),
            ])
            ->defaultSort('name')
            ->filters([
                SelectFilter::make('merchant_id')->label('Shop')->relationship('merchant', 'name')->searchable()->preload(),
                SelectFilter::make('status')->options(array_combine(self::STATUSES, self::STATUSES))
                    ->query(fn (Builder $query, array $data) => match ($data['value'] ?? null) {
                        'Visible' => $query->whereNull('deleted_at')->onMenu(),
                        'Off (partner)' => $query->whereNull('deleted_at')->whereNull('admin_hidden_at')->where('is_active', false),
                        'Hidden by admin' => $query->whereNull('deleted_at')->whereNotNull('admin_hidden_at'),
                        'Removed' => $query->whereNotNull('deleted_at'),
                        default => $query,
                    }),
            ])
            ->recordActions([ViewAction::make(), ModerationActions::hide(), ModerationActions::restore()]);
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Food')->columns(2)->schema([
                TextEntry::make('name'),
                TextEntry::make('merchant.name')->label('Shop'),
                TextEntry::make('price_sen')->label('Price')->formatStateUsing(fn (int $state) => self::money($state)),
                TextEntry::make('stock'),
                TextEntry::make('status')->state(fn (Food $f) => self::status($f)),
                TextEntry::make('admin_hidden_reason')->label('Reason hidden')->placeholder('Not hidden'),
                TextEntry::make('rating')->state(fn (Food $f) => self::rating($f)),
                TextEntry::make('tags')->state(fn (Food $f) => $f->tags->pluck('name')->sort()->values()->all() ?: ['No tags'])->badge(),
                TextEntry::make('description')->placeholder('No description')->columnSpanFull(),
                ImageEntry::make('photo')->state(fn (Food $f) => MerchantBrowse::imageUrl($f->image_path))->placeholder('No photo'),
            ]),
            Section::make('Newest reviews')->schema([
                TextEntry::make('reviews')->hiddenLabel()->listWithLineBreaks()
                    ->state(fn (Food $f) => FoodRating::query()->where('food_id', $f->id)->with('user:id,name')->latest('updated_at')->latest('id')->limit(5)->get()
                        ->map(fn (FoodRating $r) => "{$r->stars} of 5, {$r->user->reviewerName()}: ".($r->comment ?? 'no comment').($r->hidden_at ? ' (hidden)' : ''))->all() ?: ['No reviews yet']),
            ]),
        ]);
    }

    public static function getPages(): array
    {
        return ['index' => ListFoods::route('/')];
    }
}
