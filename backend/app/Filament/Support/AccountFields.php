<?php

namespace App\Filament\Support;

use App\Enums\AccountStatus;
use App\Models\User;
use App\Support\Email;
use Closure;
use Filament\Forms\Components\TextInput;
use Illuminate\Database\Eloquent\Model;

/** Name and email inputs shared by the Admins and Partners forms. */
final class AccountFields
{
    public static function name(string $label = 'Name'): TextInput
    {
        return TextInput::make('name')->label($label)->required()->trim()->maxLength(100);
    }

    /** Unique among all users (not just this role); editable only while the invite is pending. */
    public static function email(): TextInput
    {
        return TextInput::make('email')->email()->required()->maxLength(255)
            ->disabled(fn (?Model $record) => $record && $record->accountStatus() !== AccountStatus::Invited)
            ->helperText(fn (?Model $record) => $record ? 'Can be changed until the invite is accepted. Changing it sends a new invite.' : null)
            ->rules([fn (?Model $record): Closure => function (string $attribute, mixed $value, Closure $fail) use ($record) {
                $taken = User::query()->where('email', Email::normalise($value))
                    ->when($record, fn ($q) => $q->whereKeyNot($record->getKey()))->exists();
                $taken && $fail('This email already belongs to an account.');
            }]);
    }
}
