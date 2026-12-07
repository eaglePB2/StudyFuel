<?php

namespace App\Filament\Resources\Shops;

use App\Filament\Resources\Partners\PartnerResource;
use App\Filament\Resources\Shops\Pages\ListShops;
use App\Filament\Support\AccountActions;
use App\Filament\Support\ModerationActions;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\Merchant;
use App\Models\MerchantHour;
use App\Support\MerchantBrowse;
use App\Support\OpeningHours;
use BackedEnum;
use Carbon\CarbonImmutable;
use Filament\Actions\ViewAction;
use Filament\Infolists\Components\ImageEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use UnitEnum;

/** Shops of the partners: look, hide, list again. The shop's content stays the partner's. */
class ShopResource extends Resource
{
    protected static ?string $model = Merchant::class;

    protected static ?string $modelLabel = 'shop';

    protected static string|UnitEnum|null $navigationGroup = 'Catalogue';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-building-storefront';

    protected static ?int $navigationSort = 1;

    protected static ?string $recordTitleAttribute = 'name';

    private const STATUSES = ['Listed', 'Hidden by admin', 'Partner deactivated'];

    private const DAYS = [1 => 'Monday', 2 => 'Tuesday', 3 => 'Wednesday', 4 => 'Thursday', 5 => 'Friday', 6 => 'Saturday', 7 => 'Sunday'];

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->with(['user', 'hours'])->select('merchants.*')
            ->withCount(['foods as visible_foods_count' => fn ($q) => $q->onMenu()])
            ->addSelect(['rating_average' => FoodRating::query()->selectRaw('round(avg(stars), 1)')->whereNull('hidden_at')
                ->whereIn('food_id', Food::withTrashed()->select('id')->whereColumn('merchant_id', 'merchants.id'))]);
    }

    public static function status(Merchant $shop): string
    {
        return match (true) {
            $shop->is_active => 'Listed',
            $shop->user->deactivated_at !== null => 'Partner deactivated',
            default => 'Hidden by admin',
        };
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns(self::columns())
            ->defaultSort('name')
            ->filters([
                SelectFilter::make('status')->options(array_combine(self::STATUSES, self::STATUSES))
                    ->query(fn (Builder $query, array $data) => match ($data['value'] ?? null) {
                        'Listed' => $query->where('is_active', true),
                        'Hidden by admin' => $query->where('is_active', false)->whereHas('user', fn ($u) => $u->whereNull('deactivated_at')),
                        'Partner deactivated' => $query->where('is_active', false)->whereHas('user', fn ($u) => $u->whereNotNull('deactivated_at')),
                        default => $query,
                    }),
                TernaryFilter::make('paused')->queries(
                    true: fn (Builder $query) => $query->pausedNow(),
                    false: fn (Builder $query) => $query->pausedNow(false),
                    blank: fn (Builder $query) => $query,
                ),
            ])
            ->recordActions([
                ViewAction::make(),
                ModerationActions::hide(),
                ModerationActions::restore('List again'),
            ])
            ->headerActions([AccountActions::exportCsv('shops', [
                'Shop' => fn (Merchant $r) => $r->name,
                'Partner' => fn (Merchant $r) => $r->user->name,
                'Partner email' => fn (Merchant $r) => $r->user->email,
                'Status' => fn (Merchant $r) => self::status($r),
                'Reason' => fn (Merchant $r) => $r->unlisted_reason,
                'Open now' => fn (Merchant $r) => self::openNow($r),
                'Paused' => fn (Merchant $r) => self::paused($r),
                'Visible foods' => fn (Merchant $r) => $r->visible_foods_count,
                'Rating' => fn (Merchant $r) => $r->rating_average,
            ])]);
    }

    /** @return list<TextColumn> */
    private static function columns(): array
    {
        return [
            TextColumn::make('name')->label('Shop')->searchable()->sortable(),
            TextColumn::make('user.name')->label('Partner')->searchable()
                ->url(fn (Merchant $r) => PartnerResource::getUrl('edit', ['record' => $r->user_id])),
            TextColumn::make('status')->state(fn (Merchant $r) => self::status($r))->badge()
                ->color(fn (string $state) => $state === 'Listed' ? 'success' : 'gray'),
            TextColumn::make('open_now')->label('Open now')->state(fn (Merchant $r) => self::openNow($r)),
            TextColumn::make('paused')->state(fn (Merchant $r) => self::paused($r)),
            TextColumn::make('visible_foods_count')->label('Visible foods'),
            TextColumn::make('rating_average')->label('Rating')->placeholder('No ratings'),
        ];
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Shop')->columns(2)->schema([
                TextEntry::make('name'),
                TextEntry::make('user.name')->label('Partner'),
                TextEntry::make('phone')->placeholder('Not set'),
                TextEntry::make('email')->placeholder('Not set'),
                TextEntry::make('address')->placeholder('Not set'),
                TextEntry::make('description')->placeholder('Not set'),
                ImageEntry::make('photo')->state(fn (Merchant $r) => MerchantBrowse::imageUrl($r->image_path))->placeholder('No photo'),
            ]),
            Section::make('Status')->columns(2)->schema([
                TextEntry::make('status')->state(fn (Merchant $r) => self::status($r)),
                TextEntry::make('unlisted_reason')->label('Reason')->placeholder('None'),
                TextEntry::make('paused')->state(fn (Merchant $r) => self::paused($r)),
                TextEntry::make('open_now')->label('Open now')->state(fn (Merchant $r) => self::openNow($r)),
            ]),
            Section::make('Opening hours')->description('Campus time ('.config('studyfuel.timezone').')')->schema([
                TextEntry::make('hours')->hiddenLabel()->listWithLineBreaks()->state(fn (Merchant $r) => self::hoursLines($r)),
            ]),
        ]);
    }

    public static function openNow(Merchant $shop): string
    {
        return OpeningHours::isOpen($shop->hours, CarbonImmutable::now()) ? 'Yes' : 'No';
    }

    public static function paused(Merchant $shop): string
    {
        return match (true) {
            ! $shop->isPaused() => 'No',
            $shop->paused_until === null => 'Until the stall reopens',
            default => 'Until '.$shop->paused_until->setTimezone(config('studyfuel.timezone'))->format('H:i'),
        };
    }

    /** @return list<string> one line per weekday, closed days included */
    public static function hoursLines(Merchant $shop): array
    {
        $byDay = $shop->hours->keyBy('weekday');

        return array_map(function (string $day, int $weekday) use ($byDay): string {
            /** @var MerchantHour|null $h */
            $h = $byDay->get($weekday);
            $hm = fn (?string $t) => substr((string) $t, 0, 5);
            $break = $h?->break_starts_at ? ', break '.$hm($h->break_starts_at).' to '.$hm($h->break_ends_at) : '';

            return $day.': '.($h ? $hm($h->opens_at).' to '.$hm($h->closes_at).$break : 'closed');
        }, self::DAYS, array_keys(self::DAYS));
    }

    public static function getPages(): array
    {
        return ['index' => ListShops::route('/')];
    }
}
