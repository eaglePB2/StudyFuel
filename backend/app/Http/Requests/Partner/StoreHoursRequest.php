<?php

namespace App\Http\Requests\Partner;

use Illuminate\Contracts\Validation\Validator;
use Illuminate\Foundation\Http\FormRequest;

/** PUT /partner/store/hours: the whole week; errors are keyed `hours.N.field`. */
class StoreHoursRequest extends FormRequest
{
    private const TIME = '/^([01]\d|2[0-3]):[0-5]\d$/';

    /** @return array<string, mixed> */
    public function rules(): array
    {
        $time = ['bail', 'string', 'regex:'.self::TIME];

        return [
            'hours' => ['present', 'array', 'max:7'],
            'hours.*' => ['array'],
            'hours.*.weekday' => ['bail', 'required', 'integer:strict', 'between:1,7', 'distinct'],
            'hours.*.opens_at' => ['required', ...$time],
            'hours.*.closes_at' => ['required', ...$time],
            'hours.*.break_starts_at' => ['nullable', ...$time],
            'hours.*.break_ends_at' => ['nullable', ...$time],
        ];
    }

    /** @return list<\Closure> the cross-field order rules, on rows whose times are well formed */
    public function after(): array
    {
        return [function (Validator $v) {
            foreach ((array) $this->input('hours') as $i => $row) {
                if (is_array($row)) {
                    $this->checkOrder($v, $i, $row);
                }
            }
        }];
    }

    /** @param  array<string, mixed>  $row */
    private function checkOrder(Validator $v, int|string $i, array $row): void
    {
        $t = fn (string $f) => $row[$f] ?? null;
        $valid = fn (string $f) => ! $v->errors()->has("hours.$i.$f");
        $fail = fn (string $f, string $msg) => $v->errors()->add("hours.$i.$f", $msg);

        if ($valid('opens_at') && $valid('closes_at') && is_string($t('opens_at')) && is_string($t('closes_at')) && $t('opens_at') >= $t('closes_at')) {
            $fail('closes_at', 'The closing time must be after the opening time.');
        }

        [$bs, $be] = [$t('break_starts_at'), $t('break_ends_at')];
        if (($bs === null) !== ($be === null)) {
            $fail($bs === null ? 'break_starts_at' : 'break_ends_at', 'A break needs both a start and an end.');
        } elseif ($bs !== null && $valid('break_starts_at') && $valid('break_ends_at')) {
            $this->checkBreak($fail, $t('opens_at'), $bs, $be, $t('closes_at'));
        }
    }

    private function checkBreak(\Closure $fail, mixed $opens, string $bs, string $be, mixed $closes): void
    {
        if (is_string($opens) && $bs <= $opens) {
            $fail('break_starts_at', 'The break must start after opening.');
        }
        if ($be <= $bs) {
            $fail('break_ends_at', 'The break must end after it starts.');
        } elseif (is_string($closes) && $be >= $closes) {
            $fail('break_ends_at', 'The break must end before closing.');
        }
    }
}
