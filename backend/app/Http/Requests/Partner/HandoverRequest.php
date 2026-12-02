<?php

namespace App\Http\Requests\Partner;

use Illuminate\Foundation\Http\FormRequest;

/** Exactly one of `pickup_token` (base64url, 43 chars) or `code` (any case, `SF-` optional). */
class HandoverRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        $code = $this->input('code');
        if (is_string($code)) {
            $code = strtoupper(trim($code));
            $this->merge(['code' => str_starts_with($code, 'SF-') ? $code : 'SF-'.$code]);
        }
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'pickup_token' => ['required_without:code', 'prohibits:code', 'string', 'regex:/^[A-Za-z0-9_-]{43}$/'],
            'code' => ['required_without:pickup_token', 'prohibits:pickup_token', 'string', 'regex:/^SF-[2-9A-HJ-NP-Z]{6}$/'],
        ];
    }
}
