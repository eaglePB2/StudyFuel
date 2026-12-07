<?php

namespace App\Filament\Support;

use App\Services\Admin\Moderation;
use Filament\Actions\Action;
use Filament\Forms\Components\Checkbox;
use Filament\Forms\Components\Textarea;
use Illuminate\Database\Eloquent\Model;

/** The one hide / restore pair of the Shops, Foods and Reviews tables; the rules are in Moderation. */
final class ModerationActions
{
    public static function hide(string $label = 'Hide'): Action
    {
        return Action::make('hide')->label($label)->icon('heroicon-o-eye-slash')->color('danger')
            ->authorize('manage')
            ->visible(fn (Model $record) => self::actionable($record) && ! app(Moderation::class)->isHidden($record))
            ->modalHeading($label)
            ->modalDescription('Students stop seeing it. The partner still sees it, marked as hidden by an admin, with your reason.')
            ->schema([
                Textarea::make('reason')->label('Reason')->required()->minLength(5)->maxLength(300),
                Checkbox::make('email')->label('Also email the partner')->default(false),
            ])
            ->action(function (Model $record, array $data, Action $action) {
                AccountActions::guard(fn () => app(Moderation::class)->hide($record, $data['reason'], (bool) $data['email']));
                $action->successNotificationTitle('Hidden')->success();
            });
    }

    public static function restore(string $label = 'Restore'): Action
    {
        return Action::make('restore')->label($label)->icon('heroicon-o-eye')
            ->authorize('manage')
            ->visible(fn (Model $record) => self::actionable($record) && app(Moderation::class)->isHidden($record))
            ->modalHeading($label)
            ->schema([Checkbox::make('email')->label('Also email the partner')->default(false)])
            ->action(function (Model $record, array $data, Action $action) {
                AccountActions::guard(fn () => app(Moderation::class)->restore($record, (bool) $data['email']));
                $action->successNotificationTitle('Done')->success();
            });
    }

    /** A removed (soft-deleted) food is the partner's to delete: neither action applies. */
    private static function actionable(Model $record): bool
    {
        return ! method_exists($record, 'trashed') || ! $record->trashed();
    }
}
