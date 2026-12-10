<?php

namespace App\Filament\Support;

use App\Enums\AccountStatus;
use App\Models\User;
use App\Services\Admin\AccountRuleException;
use App\Services\Admin\Accounts;
use App\Services\Admin\Audit;
use App\Support\Csv;
use Closure;
use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Support\Exceptions\Halt;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;

/** Row actions, status column/filter and CSV export shared by the Admins, Partners and Students tables. */
final class AccountActions
{
    /**
     * Runs a change; a refused rule (self, last super admin, wrong state) becomes a red notification and stops
     * the action or the form save. The rules themselves live in Accounts, not here.
     */
    public static function guard(Closure $change): void
    {
        try {
            $change();
        } catch (AccountRuleException $e) {
            Notification::make()->title($e->getMessage())->danger()->send();

            throw new Halt;
        }
    }

    /**
     * @return list<Action>
     */
    public static function row(bool $accountsHaveInvites = true, string $reactivateNote = ''): array
    {
        $actions = [
            Action::make('resendInvite')->label('Resend invite')->icon('heroicon-o-envelope')
                ->visible(fn (User $record) => $record->accountStatus() === AccountStatus::Invited)
                ->requiresConfirmation()->modalDescription('A new link is emailed and the old one stops working.')
                ->action(function (User $record, Action $action) {
                    self::guard(fn () => app(Accounts::class)->resendInvite($record));
                    $action->successNotificationTitle('Invite sent')->success();
                }),
            Action::make('sendReset')->label('Send password reset')->icon('heroicon-o-key')
                ->visible(fn (User $record) => $record->accountStatus() === AccountStatus::Active)
                ->requiresConfirmation()->modalDescription('The person gets an email to choose a new password. You never see it.')
                ->action(function (User $record, Action $action) {
                    self::guard(fn () => app(Accounts::class)->sendPasswordReset($record));
                    $action->successNotificationTitle('Password reset sent')->success();
                }),
            Action::make('deactivate')->label('Deactivate')->icon('heroicon-o-no-symbol')->color('danger')
                ->visible(fn (User $record) => $record->accountStatus() === AccountStatus::Active)
                ->requiresConfirmation()
                ->action(function (User $record, Action $action) {
                    self::guard(fn () => app(Accounts::class)->deactivate($record));
                    $action->successNotificationTitle('Deactivated')->success();
                }),
            Action::make('reactivate')->label('Reactivate')->icon('heroicon-o-arrow-path')
                ->visible(fn (User $record) => $record->accountStatus() === AccountStatus::Deactivated)
                ->requiresConfirmation()->modalDescription($reactivateNote ?: null)
                ->action(function (User $record, Action $action) {
                    self::guard(fn () => app(Accounts::class)->reactivate($record));
                    $action->successNotificationTitle('Reactivated')->success();
                }),
        ];

        $actions = $accountsHaveInvites ? $actions : array_slice($actions, 2); // students: no invite, no reset

        return array_map(fn (Action $a) => $a->authorize('manage'), $actions);
    }

    public static function statusColumn(): TextColumn
    {
        return TextColumn::make('status')
            ->state(fn (User $record) => $record->accountStatus()->label())
            ->badge()
            ->color(fn (string $state) => match ($state) {
                'Active' => 'success',
                'Invited' => 'warning',
                default => 'gray',
            });
    }

    public static function statusFilter(bool $invitable = true): SelectFilter
    {
        $labels = array_map(fn (AccountStatus $s) => $s->label(), AccountStatus::cases());
        $options = array_combine($labels, $labels);
        $invitable || array_shift($options); // students are never Invited

        return SelectFilter::make('status')->options($options)
            ->query(fn (Builder $query, array $data) => match ($data['value'] ?? null) {
                'Invited' => $query->whereNull('email_verified_at'),
                'Active' => $invitable ? $query->whereNotNull('email_verified_at')->whereNull('deactivated_at') : $query->whereNull('deactivated_at'),
                'Deactivated' => $query->whereNotNull('deactivated_at'),
                default => $query,
            });
    }

    /**
     * "Export CSV" of the table's current search, filters and sort, with one audit entry (`export.<name>`, row count).
     * The file is `<name>.csv` unless `$filename` says otherwise.
     *
     * @param  array<string, Closure(User): mixed>  $columns  header => cell
     */
    public static function exportCsv(string $name, array $columns, ?string $filename = null): Action
    {
        return Action::make('export')->label('Export CSV')->icon('heroicon-o-arrow-down-tray')->color('gray')
            ->authorize('export')
            ->action(function ($livewire) use ($name, $columns, $filename) {
                // shortcut: rows are loaded in memory; these tables are campus-sized, switch to cursor() past ~50k rows.
                $rows = $livewire->getFilteredSortedTableQuery()->get();
                DB::transaction(fn () => app(Audit::class)->record("export.{$name}", null, ['rows' => [null, $rows->count()]]));

                return Csv::download($filename ?? "{$name}.csv", array_keys($columns), $rows->map(fn ($record) => array_map(fn (Closure $cell) => $cell($record), $columns)));
            });
    }
}
