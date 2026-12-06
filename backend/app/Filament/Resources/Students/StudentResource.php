<?php

namespace App\Filament\Resources\Students;

use App\Filament\Resources\Students\Pages\ListStudents;
use App\Filament\Resources\Students\Pages\ViewStudent;
use App\Filament\Support\AccountActions;
use App\Models\Accounts\Student;
use App\Models\Order;
use BackedEnum;
use Filament\Actions\ViewAction;
use Filament\Infolists\Components\RepeatableEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use UnitEnum;

/** Students self-register: admins view, deactivate and reactivate only. */
class StudentResource extends Resource
{
    protected static ?string $model = Student::class;

    protected static string|UnitEnum|null $navigationGroup = 'Accounts';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-academic-cap';

    protected static ?int $navigationSort = 2;

    protected static ?string $recordTitleAttribute = 'name';

    public static function getEloquentQuery(): Builder
    {
        return parent::getEloquentQuery()->withCount(['orders as collected_orders_count' => fn ($q) => $q->where('status', 'collected')]);
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make()->columns(3)->schema([
                TextEntry::make('name'),
                TextEntry::make('email'),
                TextEntry::make('phone'),
                TextEntry::make('verified')->state(fn (Student $record) => $record->email_verified_at ? 'Yes' : 'No'),
                TextEntry::make('status')->state(fn (Student $record) => $record->accountStatus()->label()),
                TextEntry::make('collected_orders_count')->label('Orders collected'),
                TextEntry::make('created_at')->label('Joined')->dateTime(),
            ]),
            Section::make('Latest orders')->schema([
                RepeatableEntry::make('latest_orders')->hiddenLabel()->columns(5)
                    ->state(fn (Student $record) => $record->orders()->with('merchant:id,name')->latest('id')->limit(10)->get()
                        ->map(fn (Order $o) => [
                            'code' => $o->code,
                            'stall' => $o->merchant->name,
                            'total' => 'RM '.number_format($o->total_sen / 100, 2),
                            'status' => $o->status->value,
                            'paid_at' => $o->paid_at?->timezone(config('studyfuel.timezone'))->format('j M Y H:i') ?? 'not paid',
                        ])->all())
                    ->schema([
                        TextEntry::make('code'), TextEntry::make('stall'), TextEntry::make('total'),
                        TextEntry::make('status'), TextEntry::make('paid_at')->label('Paid'),
                    ]),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('name')->searchable(),
                TextColumn::make('email')->searchable(),
                TextColumn::make('phone')->searchable(),
                IconColumn::make('verified')->boolean()->state(fn (Student $record) => $record->email_verified_at !== null),
                AccountActions::statusColumn(),
                TextColumn::make('collected_orders_count')->label('Orders collected'),
                TextColumn::make('created_at')->label('Joined')->dateTime()->sortable(),
            ])
            ->defaultSort('created_at', 'desc')
            ->filters([
                TernaryFilter::make('verified')->nullable()->attribute('email_verified_at'),
                AccountActions::statusFilter(invitable: false),
            ])
            ->recordActions([...AccountActions::row(accountsHaveInvites: false), ViewAction::make()])
            ->headerActions([AccountActions::exportCsv('students', [
                'Name' => fn ($r) => $r->name,
                'Email' => fn ($r) => $r->email,
                'Phone' => fn ($r) => $r->phone,
                'Verified' => fn ($r) => $r->email_verified_at ? 'yes' : 'no',
                'Status' => fn ($r) => $r->accountStatus()->label(),
                'Orders collected' => fn ($r) => $r->collected_orders_count,
                'Joined' => fn ($r) => $r->created_at->timezone(config('studyfuel.timezone'))->format('Y-m-d H:i'),
            ])]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ListStudents::route('/'),
            'view' => ViewStudent::route('/{record}'),
        ];
    }
}
