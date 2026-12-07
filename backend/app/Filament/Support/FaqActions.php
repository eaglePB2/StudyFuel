<?php

namespace App\Filament\Support;

use App\Services\Admin\Faq;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Illuminate\Database\Eloquent\Model;

/** Create, edit, delete and move up/down of the FAQ categories and entries: one set for both, over the Faq service. */
final class FaqActions
{
    /** @param class-string<Model> $model */
    public static function create(string $model): CreateAction
    {
        return CreateAction::make()->using(fn (array $data) => app(Faq::class)->save(new $model, $data));
    }

    /** @return list<Action> */
    public static function row(): array
    {
        return [
            Action::make('moveUp')->label('Move up')->icon('heroicon-o-arrow-up')->iconButton()->authorize('update')
                ->action(fn (Model $record) => app(Faq::class)->move($record, -1)),
            Action::make('moveDown')->label('Move down')->icon('heroicon-o-arrow-down')->iconButton()->authorize('update')
                ->action(fn (Model $record) => app(Faq::class)->move($record, 1)),
            EditAction::make()->using(fn (Model $record, array $data) => app(Faq::class)->save($record, $data)),
            DeleteAction::make()->using(function (Model $record): bool {
                AccountActions::guard(fn () => app(Faq::class)->delete($record));

                return true;
            }),
        ];
    }
}
