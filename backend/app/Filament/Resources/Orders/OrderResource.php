<?php

namespace App\Filament\Resources\Orders;

use App\Enums\OrderStatus;
use App\Filament\Resources\Orders\Pages\ListOrders;
use App\Filament\Resources\Orders\Pages\ViewOrder;
use App\Filament\Resources\Shops\ShopResource;
use App\Filament\Resources\Students\StudentResource;
use App\Filament\Support\AccountActions;
use App\Models\Merchant;
use App\Models\Order;
use BackedEnum;
use Carbon\Carbon;
use Closure;
use Filament\Actions\Action;
use Filament\Actions\ViewAction;
use Filament\Forms\Components\DatePicker;
use Filament\Infolists\Components\RepeatableEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use UnitEnum;

/** Orders of every shop: search, look, refund (docs/admin/af-p3-orders.md). Rows are never created, edited or deleted here. */
class OrderResource extends Resource
{
    protected static ?string $model = Order::class;

    protected static string|UnitEnum|null $navigationGroup = 'Sales';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-receipt-percent';

    protected static ?string $recordTitleAttribute = 'code';

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->with(['user:id,name,email', 'merchant:id,name', 'payment']);
    }

    /** Sen as plain "12.50" (the screens add the RM). */
    public static function rm(int $sen): string
    {
        return number_format($sen / 100, 2);
    }

    public static function statusLabel(OrderStatus $status): string
    {
        return ucfirst(str_replace('_', ' ', $status->value));
    }

    /** @return array<string, string> status value => label */
    private static function statusOptions(): array
    {
        return array_column(array_map(fn (OrderStatus $s) => [$s->value, self::statusLabel($s)], OrderStatus::cases()), 1, 0);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('code')->searchable()->sortable()->fontFamily('mono'),
                TextColumn::make('user.name')->label('Student')->state(fn (Order $r) => $r->user->reviewerName())
                    ->searchable(['name', 'email'])
                    ->url(fn (Order $r) => StudentResource::getUrl('view', ['record' => $r->user_id])),
                TextColumn::make('merchant.name')->label('Shop')->searchable()
                    ->url(fn (Order $r) => ShopResource::getUrl('index', ['tableSearch' => $r->merchant->name])),
                TextColumn::make('total_sen')->label('Total')->formatStateUsing(fn (int $state) => 'RM '.self::rm($state))->sortable(),
                TextColumn::make('status')->badge()->formatStateUsing(fn (OrderStatus $state) => self::statusLabel($state))
                    ->color(fn (OrderStatus $state) => match ($state) {
                        OrderStatus::Collected => 'success',
                        OrderStatus::Paid, OrderStatus::Preparing, OrderStatus::Ready => 'primary',
                        OrderStatus::Refunded => 'warning',
                        default => 'gray',
                    }),
                TextColumn::make('paid_at')->label('Paid at')->dateTime('j M Y H:i')->placeholder('Not paid')->sortable(),
                // Ascending puts ASAP (null) last: Postgres default.
                TextColumn::make('pickup_at')->label('Pickup')->dateTime('d M H:i')->placeholder('ASAP')->sortable(),
                TextColumn::make('created_at')->label('Created')->dateTime('j M Y H:i')->sortable(),
            ])
            ->defaultSort('created_at', 'desc')
            // The badge shows the active-filter count; the name must contain that visible text (axe label-content-name-mismatch).
            ->filtersTriggerAction(fn (Action $action) => $action->label(($n = $table->getActiveFiltersCount()) ? "$n active filters" : 'Filter'))
            ->filters([
                SelectFilter::make('status')->multiple()->options(self::statusOptions())
                    ->default(array_map(fn (OrderStatus $s) => $s->value, [...OrderStatus::chain(), OrderStatus::Refunded])) // "Paid and later": abandoned checkouts stay out of sight
                    ->query(fn (Builder $query, array $data) => $data['values'] ? $query->whereIn('orders.status', $data['values']) : $query),
                SelectFilter::make('shop')->options(fn () => Merchant::query()->orderBy('name')->pluck('name', 'id')->all())->searchable()
                    ->query(fn (Builder $query, array $data) => $data['value'] ? $query->where('orders.merchant_id', $data['value']) : $query),
                Filter::make('paid_at')->schema([DatePicker::make('paid_from')->label('Paid from'), DatePicker::make('paid_until')->label('Paid until')])
                    ->query(fn (Builder $query, array $data) => $query
                        ->when($data['paid_from'] ?? null, fn ($q, $d) => $q->where('orders.paid_at', '>=', Carbon::parse($d, config('studyfuel.timezone'))->startOfDay()->utc()))
                        ->when($data['paid_until'] ?? null, fn ($q, $d) => $q->where('orders.paid_at', '<=', Carbon::parse($d, config('studyfuel.timezone'))->endOfDay()->utc()))),
            ])
            ->recordActions([ViewAction::make()])
            ->headerActions([AccountActions::exportCsv('orders', [
                'Code' => fn (Order $r) => $r->code,
                'Created' => fn (Order $r) => self::stamp($r->created_at),
                'Paid at' => fn (Order $r) => self::stamp($r->paid_at),
                'Pickup at' => fn (Order $r) => self::stamp($r->pickup_at),
                'Status' => fn (Order $r) => $r->status->value,
                'Shop' => fn (Order $r) => $r->merchant->name,
                'Student name' => fn (Order $r) => $r->user->name,
                'Student email' => fn (Order $r) => $r->user->email,
                'Total (RM)' => fn (Order $r) => self::rm($r->total_sen),
                'Refunded at' => fn (Order $r) => self::stamp($r->refunded_at),
                'Refund reason' => fn (Order $r) => $r->refund_reason,
            ])]);
    }

    private static function stamp(?Carbon $time): string
    {
        return $time?->timezone(config('studyfuel.timezone'))->format('Y-m-d H:i') ?? '';
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('Order')->columns(3)->schema([
                TextEntry::make('code')->fontFamily('mono'),
                TextEntry::make('status')->badge()->formatStateUsing(fn (OrderStatus $state) => self::statusLabel($state)),
                TextEntry::make('total_sen')->label('Total')->formatStateUsing(fn (int $state) => 'RM '.self::rm($state)),
                TextEntry::make('pickup_at')->label('Pickup')->dateTime('d M H:i')->placeholder('ASAP'),
                TextEntry::make('student')->state(fn (Order $r) => $r->user->name.' ('.$r->user->email.')')
                    ->url(fn (Order $r) => StudentResource::getUrl('view', ['record' => $r->user_id])),
                TextEntry::make('shop')->state(fn (Order $r) => $r->merchant->name)
                    ->url(fn (Order $r) => ShopResource::getUrl('index', ['tableSearch' => $r->merchant->name])),
            ]),
            Section::make('Items')->schema([
                RepeatableEntry::make('items')->hiddenLabel()->columns(4)->schema([
                    TextEntry::make('name'),
                    TextEntry::make('unit_price_sen')->label('Unit price')->formatStateUsing(fn (int $state) => 'RM '.self::rm($state)),
                    TextEntry::make('quantity'),
                    TextEntry::make('line_total_sen')->label('Line total')->formatStateUsing(fn (int $state) => 'RM '.self::rm($state)),
                ]),
                TextEntry::make('order_total')->label('Order total')->state(fn (Order $r) => 'RM '.self::rm($r->total_sen)),
            ]),
            Section::make('Timeline')->description('Campus time ('.config('studyfuel.timezone').')')->columns(3)->schema(
                // A step that did not happen is left out: no placeholder.
                array_map(fn (array $step) => TextEntry::make($step[0])->label($step[1])->dateTime('j M Y H:i')->visible(fn (Order $r) => $r->{$step[0]} !== null), [
                    ['created_at', 'Created'], ['paid_at', 'Paid'], ['preparing_at', 'Preparing'],
                    ['marked_ready_at', 'Ready'], ['collected_at', 'Collected'], ['refunded_at', 'Refunded'],
                ]),
            ),
            Section::make('Payment')->columns(3)->visible(fn (Order $r) => $r->payment !== null)->schema([
                TextEntry::make('payment.driver')->label('Driver')->formatStateUsing(fn (string $state) => $state === 'fake' ? 'Demo' : $state), // the internal key stays `fake`
                TextEntry::make('payment.provider_order_id')->label('Provider order id'),
                TextEntry::make('payment.capture_id')->label('Capture id')->placeholder('Not captured'),
                TextEntry::make('payment.amount_sen')->label('Amount')->formatStateUsing(fn (int $state) => 'RM '.self::rm($state)),
                TextEntry::make('payment.captured_at')->label('Captured at')->dateTime('j M Y H:i')->placeholder('Not captured'),
                TextEntry::make('payment.refund_id')->label('Refund id')->visible(fn (Order $r) => $r->status === OrderStatus::Refunded),
                TextEntry::make('payment.refund_status')->label('Refund status')->visible(fn (Order $r) => $r->status === OrderStatus::Refunded),
                TextEntry::make('payment.refunded_at')->label('Refunded at')->dateTime('j M Y H:i')->visible(fn (Order $r) => $r->status === OrderStatus::Refunded),
                // Plain text under its own label (no colour-only meaning): why the Refund button is missing.
                TextEntry::make('no_capture_notice')->label('Refund')->columnSpanFull()
                    ->state("This order can't be refunded here: no payment capture was recorded. Refund it in the payment provider's dashboard.")
                    ->visible(fn (Order $r) => $r->status->isRefundable() && $r->payment?->capture_id === null),
                TextEntry::make('refund_reason')->label('Refund reason')->visible(fn (Order $r) => $r->status === OrderStatus::Refunded)->columnSpanFull(),
            ]),
        ]);
    }

    /** A non-numeric id in the URL (`/orders/create`) is a 404, not a Postgres cast error. */
    public static function resolveRecordRouteBinding(int|string $key, ?Closure $modifyQuery = null): ?Model
    {
        return ctype_digit((string) $key) ? parent::resolveRecordRouteBinding($key, $modifyQuery) : null;
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function getPages(): array
    {
        return [
            'index' => ListOrders::route('/'),
            'view' => ViewOrder::route('/{record}'),
        ];
    }
}
