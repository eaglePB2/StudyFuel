<?php

namespace App\Filament\Resources\AuditLogs;

use App\Enums\Role;
use App\Filament\Resources\Admins\AdminResource;
use App\Filament\Resources\AuditLogs\Pages\ListAdminAuditLogs;
use App\Filament\Resources\Partners\PartnerResource;
use App\Filament\Resources\Students\StudentResource;
use App\Models\AdminAuditLog;
use App\Models\Merchant;
use App\Models\User;
use BackedEnum;
use Filament\Forms\Components\DatePicker;
use Filament\Resources\Resource;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Relations\MorphTo;
use Illuminate\Support\Carbon;
use UnitEnum;

/** Read-only: no create, edit or delete page exists, and the policy refuses them. */
class AdminAuditLogResource extends Resource
{
    protected static ?string $model = AdminAuditLog::class;

    protected static ?string $slug = 'audit-log';

    protected static ?string $modelLabel = 'audit entry';

    protected static ?string $pluralModelLabel = 'Audit log';

    protected static bool $hasTitleCaseModelLabel = false; // sentence case: nav, title and breadcrumb read "Audit log"

    protected static string|UnitEnum|null $navigationGroup = 'System';

    protected static string|BackedEnum|null $navigationIcon = 'heroicon-o-clipboard-document-list';

    public static function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->with([
                'admin',
                'subject' => fn (MorphTo $subject) => $subject->morphWith([Merchant::class => ['user']]), // subjectUrl() reads a shop's partner
            ]))
            ->columns([
                TextColumn::make('created_at')->label('Time')->dateTime('j M Y H:i:s')->sortable(),
                TextColumn::make('admin.name')->label('Admin')->placeholder('System'), // no admin = an automatic action
                TextColumn::make('action')->badge()->color('gray'),
                TextColumn::make('subject')->state(fn (AdminAuditLog $record) => self::subjectLabel($record))
                    ->url(fn (AdminAuditLog $record) => self::subjectUrl($record)),
                TextColumn::make('changes')->listWithLineBreaks()
                    ->state(fn (AdminAuditLog $record) => collect($record->changes ?? [])
                        ->map(fn (array $pair, string $field) => $field.': '.self::show($pair[0]).' → '.self::show($pair[1]))->values()->all()),
            ])
            ->defaultSort('id', 'desc')
            ->filters([
                SelectFilter::make('admin_id')->label('Admin')
                    ->options(fn () => ['system' => 'System'] + User::where('role', Role::Admin)->orderBy('name')->pluck('name', 'id')->all())
                    ->query(fn (Builder $query, array $data) => match ($data['value'] ?? null) {
                        null, '' => $query,
                        'system' => $query->whereNull('admin_id'),
                        default => $query->where('admin_id', $data['value']),
                    }),
                SelectFilter::make('action')->options(fn () => AdminAuditLog::query()->distinct()->orderBy('action')->pluck('action', 'action')->all()),
                Filter::make('created_at')->schema([DatePicker::make('from'), DatePicker::make('until')])
                    ->query(fn (Builder $query, array $data) => $query
                        ->when($data['from'] ?? null, fn ($q, $d) => $q->where('created_at', '>=', Carbon::parse($d, config('studyfuel.timezone'))->startOfDay()))
                        ->when($data['until'] ?? null, fn ($q, $d) => $q->where('created_at', '<=', Carbon::parse($d, config('studyfuel.timezone'))->endOfDay()))),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => ListAdminAuditLogs::route('/')];
    }

    public static function canCreate(): bool
    {
        return false;
    }

    private static function show(mixed $value): string
    {
        return match (true) {
            $value === null => '—',
            is_bool($value) => $value ? 'yes' : 'no',
            default => (string) $value,
        };
    }

    private static function subjectLabel(AdminAuditLog $log): string
    {
        $subject = $log->subject;

        $title = $subject?->name ?? $subject?->question ?? $subject?->code; // reviews have none of these: shown by id

        return $subject ? class_basename($subject).': '.($title ?? '#'.$subject->getKey()) : ($log->subject_type ? class_basename($log->subject_type).' #'.$log->subject_id : '—');
    }

    /** Link only when the row still exists and this admin may open the page (Admins are super-admin only). */
    private static function subjectUrl(AdminAuditLog $log): ?string
    {
        $subject = $log->subject;
        $user = $subject instanceof Merchant ? $subject->user : $subject;
        if (! $user instanceof User) {
            return null;
        }

        return match ($user->role) {
            Role::Admin => auth()->user()->is_super_admin ? AdminResource::getUrl('edit', ['record' => $user]) : null,
            Role::Merchant => PartnerResource::getUrl('edit', ['record' => $user]),
            Role::Student => StudentResource::getUrl('view', ['record' => $user]),
        };
    }
}
