<?php

namespace App\Filament\Resources\Partners;

use App\Filament\Resources\Partners\Pages\CreatePartner;
use App\Filament\Resources\Partners\Pages\EditPartner;
use App\Filament\Resources\Partners\Pages\ListPartners;
use App\Filament\Support\AccountActions;
use App\Filament\Support\AccountFields;
use App\Models\Accounts\Partner;
use App\Models\Food;
use App\Models\Merchant;
use BackedEnum;
use Closure;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use UnitEnum;

/** A partner is a merchant-role user plus its one shop. */
class PartnerResource extends Resource
{
    protected static ?string $model = Partner::class;

    protected static string|UnitEnum|null $navigationGroup = 'Accounts';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-building-storefront';

    protected static ?int $navigationSort = 1;

    protected static ?string $recordTitleAttribute = 'name';

    /** Form field => merchants column. Flat keys keep one form for the account and the shop. */
    public const SHOP_FIELDS = [
        'shop_name' => 'name', 'shop_phone' => 'phone', 'shop_email' => 'email',
        'shop_address' => 'address', 'shop_description' => 'description',
    ];

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Partner account')->schema([
                AccountFields::name('Partner name'),
                AccountFields::email(),
            ]),
            Section::make('Shop')
                ->description(fn (?Model $record) => $record
                    ? 'The photo and opening hours are the partner\'s own. Reactivating a deactivated partner does not list the shop again: use List again on the Shops screen.'
                    : 'The shop starts listed, with no hours and no food, so students do not see it as open until the partner sets it up.')
                ->schema([
                    TextInput::make('shop_name')->label('Shop name')->required()->trim()->minLength(2)->maxLength(80)
                        ->rules([fn (?Model $record): Closure => function (string $attribute, mixed $value, Closure $fail) use ($record) {
                            // Same rule as docs/api/partner-store-v1.md: case-insensitive among the other shops.
                            $taken = Merchant::query()->whereRaw('lower(name) = ?', [mb_strtolower(trim($value))])
                                ->when($record?->merchant, fn ($q, $shop) => $q->whereKeyNot($shop->id))->exists();
                            $taken && $fail('Another stall already uses this name.');
                        }]),
                    TextInput::make('shop_phone')->label('Phone')->trim()->regex('/^\+?[0-9 -]+$/')->minLength(7)->maxLength(20),
                    TextInput::make('shop_email')->label('Shop email')->email()->trim()->maxLength(120),
                    TextInput::make('shop_address')->label('Address')->trim()->maxLength(200),
                    Textarea::make('shop_description')->label('Description')->maxLength(500),
                ]),
        ]);
    }

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->with('merchant')->select('users.*')->addSelect(['foods_count' => Food::query()->selectRaw('count(*)')
            ->whereIn('merchant_id', Merchant::query()->select('id')->whereColumn('merchants.user_id', 'users.id'))]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('merchant.name')->label('Shop')->searchable(),
                TextColumn::make('name')->label('Partner')->searchable(),
                TextColumn::make('email')->searchable(),
                AccountActions::statusColumn(),
                IconColumn::make('merchant.is_active')->label('Shop listed')->boolean(),
                TextColumn::make('foods_count')->label('Foods'),
                TextColumn::make('created_at')->label('Created')->dateTime()->sortable(),
            ])
            ->defaultSort('created_at', 'desc')
            ->filters([AccountActions::statusFilter()])
            ->recordActions([
                ...AccountActions::row(reactivateNote: 'The shop stays hidden from students until an admin uses List again on the Shops screen.'),
                EditAction::make(),
            ])
            ->headerActions([AccountActions::exportCsv('partners', [
                'Shop' => fn ($r) => $r->merchant?->name,
                'Partner' => fn ($r) => $r->name,
                'Email' => fn ($r) => $r->email,
                'Status' => fn ($r) => $r->accountStatus()->label(),
                'Shop listed' => fn ($r) => $r->merchant?->is_active ? 'yes' : 'no',
                'Foods' => fn ($r) => $r->foods_count,
                'Created' => fn ($r) => $r->created_at->timezone(config('studyfuel.timezone'))->format('Y-m-d H:i'),
            ])]);
    }

    /** @param  array<string, mixed>  $data  form state */
    public static function shopColumns(array $data): array
    {
        $shop = [];
        foreach (self::SHOP_FIELDS as $field => $column) {
            array_key_exists($field, $data) && $shop[$column] = filled($data[$field]) ? $data[$field] : null;
        }

        return $shop;
    }

    public static function getPages(): array
    {
        return [
            'index' => ListPartners::route('/'),
            'create' => CreatePartner::route('/create'),
            'edit' => EditPartner::route('/{record}/edit'),
        ];
    }
}
