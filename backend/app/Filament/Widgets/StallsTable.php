<?php

namespace App\Filament\Widgets;

use App\Filament\Resources\Orders\OrderResource;
use App\Filament\Resources\Shops\ShopResource;
use App\Filament\Support\AccountActions;
use App\Models\Merchant;
use App\Services\PlatformSales;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Filament\Widgets\TableWidget;
use Illuminate\Database\Eloquent\Builder;
use Livewire\Attributes\Reactive;

/** One row per listed shop, or shop with a sale or refund in the window; grouped SQL, so the query count does not grow with the shops. */
class StallsTable extends TableWidget
{
    protected static bool $isLazy = false; // rendered with the page: one request, and the data is there for a test or a screenshot

    #[Reactive]
    public string $window = PlatformSales::DEFAULT;

    protected int|string|array $columnSpan = 'full';

    private ?PlatformSales $sales = null;

    private ?int $total = null;

    private function sales(): PlatformSales
    {
        return $this->sales ??= new PlatformSales($this->window);
    }

    /** Listed (or hidden, partner deactivated) as AF-P2 Shops says it; a listed shop that is paused says Paused. */
    public static function status(Merchant $shop): string
    {
        $status = ShopResource::status($shop);

        return $status === 'Listed' && $shop->isPaused() ? 'Paused' : $status;
    }

    /** Average order in sen, half up, integers only (as PartnerSales). */
    private static function averageSen(Merchant $shop): int
    {
        return $shop->orders_count === 0 ? 0 : intdiv(2 * $shop->sales_sen + $shop->orders_count, 2 * $shop->orders_count);
    }

    /** Share of platform sales, one decimal. */
    private function share(Merchant $shop): string
    {
        $this->total ??= $this->sales()->salesSen();

        return number_format($this->total === 0 ? 0 : $shop->sales_sen / $this->total * 100, 1).'%';
    }

    private static function refunds(Merchant $shop): string
    {
        return $shop->refunds_count.' (RM '.OrderResource::rm($shop->refund_sen).')';
    }

    public function table(Table $table): Table
    {
        $sortBy = fn (string $sql) => fn (Builder $query, string $direction) => $query->orderByRaw("$sql $direction nulls last");

        return $table
            ->heading('Sales by stall')
            ->query(fn () => $this->sales()->stalls())
            ->paginated(false) // shortcut: every row at once, campus-sized; paginate past a few hundred shops.
            ->defaultSort(fn (Builder $query) => $query->orderByDesc('sales_sen')->orderBy('merchants.name'))
            ->columns([
                TextColumn::make('name')->label('Shop')->sortable()
                    ->url(fn (Merchant $r) => ShopResource::getUrl('index', ['tableSearch' => $r->name])),
                TextColumn::make('status')->state(fn (Merchant $r) => self::status($r))->badge()
                    ->color(fn (string $state) => $state === 'Listed' ? 'success' : 'gray'),
                TextColumn::make('orders_count')->label('Orders')->numeric()->alignEnd()->sortable(query: $sortBy('orders_count')),
                TextColumn::make('sales_sen')->label('Sales')->alignEnd()->formatStateUsing(fn (int $state) => 'RM '.OrderResource::rm($state))->sortable(query: $sortBy('sales_sen')),
                TextColumn::make('average')->label('Average order')->alignEnd()->state(fn (Merchant $r) => 'RM '.OrderResource::rm(self::averageSen($r)))
                    ->sortable(query: $sortBy('sales_sen::float / greatest(orders_count, 1)')),
                TextColumn::make('share')->label('Share of sales')->alignEnd()->state(fn (Merchant $r) => $this->share($r))->sortable(query: $sortBy('sales_sen')),
                TextColumn::make('refunds_count')->label('Refunds')->alignEnd()->state(fn (Merchant $r) => self::refunds($r))->sortable(query: $sortBy('refunds_count')),
                TextColumn::make('rating_average')->label('Rating')->alignEnd()->placeholder('No ratings')->sortable(query: $sortBy('rating_average')),
            ])
            ->headerActions([AccountActions::exportCsv('dashboard', [
                'Shop' => fn (Merchant $r) => $r->name,
                'Status' => fn (Merchant $r) => self::status($r),
                'Orders' => fn (Merchant $r) => $r->orders_count,
                'Sales (RM)' => fn (Merchant $r) => OrderResource::rm($r->sales_sen),
                'Average order (RM)' => fn (Merchant $r) => OrderResource::rm(self::averageSen($r)),
                'Share of sales' => fn (Merchant $r) => $this->share($r),
                'Refunds' => fn (Merchant $r) => $r->refunds_count,
                'Refunds (RM)' => fn (Merchant $r) => OrderResource::rm($r->refund_sen),
                'Rating' => fn (Merchant $r) => $r->rating_average,
            ], 'studyfuel-sales-'.$this->sales()->range.'-'.now(config('studyfuel.timezone'))->format('Y-m-d').'.csv')]);
    }
}
