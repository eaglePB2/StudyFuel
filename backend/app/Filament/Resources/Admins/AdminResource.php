<?php

namespace App\Filament\Resources\Admins;

use App\Filament\Resources\Admins\Pages\CreateAdmin;
use App\Filament\Resources\Admins\Pages\EditAdmin;
use App\Filament\Resources\Admins\Pages\ListAdmins;
use App\Filament\Support\AccountActions;
use App\Filament\Support\AccountFields;
use App\Models\Accounts\Admin;
use BackedEnum;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Toggle;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;
use UnitEnum;

/** Super admins only (AdminPolicy). */
class AdminResource extends Resource
{
    protected static ?string $model = Admin::class;

    protected static string|UnitEnum|null $navigationGroup = 'Accounts';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-shield-check';

    protected static ?int $navigationSort = 3;

    protected static ?string $recordTitleAttribute = 'name';

    public static function form(Schema $schema): Schema
    {
        return $schema->components([
            AccountFields::name(),
            AccountFields::email(),
            Toggle::make('is_super_admin')->label('Super admin')->helperText('Super admins also manage admin accounts.'),
        ]);
    }

    public static function table(Table $table): Table
    {
        $sessions = config('session.driver') === 'database';

        return $table
            ->modifyQueryUsing(fn (Builder $query) => $sessions
                ? $query->select('users.*')->selectSub(DB::table(config('session.table', 'sessions'))->selectRaw('max(last_activity)')->whereColumn('user_id', 'users.id'), 'last_active_at')
                : $query)
            ->columns([
                TextColumn::make('name')->searchable(),
                TextColumn::make('email')->searchable(),
                AccountActions::statusColumn(),
                TextColumn::make('is_super_admin')->label('Super admin')->badge()->color('primary')
                    ->state(fn (Admin $record) => $record->is_super_admin ? 'Super admin' : 'No'),
                // Last request of a live session; sessions of deactivated admins are deleted, so it is blank for them.
                TextColumn::make('last_active_at')->label('Last active')->visible($sessions)
                    // Real text, not null: a null state renders Filament's grey placeholder, which fails contrast.
                    ->state(fn (Admin $record) => $record->last_active_at
                        ? now()->setTimestamp($record->last_active_at)->timezone(config('studyfuel.timezone'))->format('M j, Y H:i:s')
                        : 'Never'),
                TextColumn::make('created_at')->label('Created')->dateTime()->sortable(),
            ])
            ->defaultSort('created_at', 'desc')
            ->filters([AccountActions::statusFilter()])
            ->recordActions([...AccountActions::row(), EditAction::make()])
            ->headerActions([AccountActions::exportCsv('admins', [
                'Name' => fn ($r) => $r->name,
                'Email' => fn ($r) => $r->email,
                'Status' => fn ($r) => $r->accountStatus()->label(),
                'Super admin' => fn ($r) => $r->is_super_admin ? 'yes' : 'no',
                'Created' => fn ($r) => $r->created_at->timezone(config('studyfuel.timezone'))->format('Y-m-d H:i'),
            ])]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ListAdmins::route('/'),
            'create' => CreateAdmin::route('/create'),
            'edit' => EditAdmin::route('/{record}/edit'),
        ];
    }
}
