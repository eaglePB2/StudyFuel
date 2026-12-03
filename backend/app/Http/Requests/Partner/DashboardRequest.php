<?php

namespace App\Http\Requests\Partner;

use Illuminate\Foundation\Http\FormRequest;

class DashboardRequest extends FormRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return ['range' => ['required', 'string', 'in:today,7d,30d']];
    }
}
