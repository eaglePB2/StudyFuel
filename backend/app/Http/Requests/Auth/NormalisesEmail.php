<?php

namespace App\Http\Requests\Auth;

use App\Support\Email;

trait NormalisesEmail
{
    protected function prepareForValidation(): void
    {
        if (($email = Email::normalise($this->input('email'))) !== null) {
            $this->merge(['email' => $email]);
        }
    }
}
