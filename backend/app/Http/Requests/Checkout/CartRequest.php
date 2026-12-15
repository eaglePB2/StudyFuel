<?php

namespace App\Http\Requests\Checkout;

use Illuminate\Foundation\Http\FormRequest;

/** Body of POST /checkout/quote and POST /orders. */
class CartRequest extends FormRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'merchant_id' => ['required', 'integer', 'min:1', 'max:9223372036854775807'],
            'pickup_at' => ['nullable', 'date'],
            'items' => ['required', 'array', 'min:1', 'max:20'],
            'items.*.food_id' => ['required', 'integer', 'min:1', 'max:9223372036854775807', 'distinct'],
            'items.*.quantity' => ['required', 'integer', 'min:1', 'max:20'],
        ];
    }

    /** @return list<array{food_id: int, quantity: int}> */
    public function cartItems(): array
    {
        return array_map(
            fn (array $i) => ['food_id' => (int) $i['food_id'], 'quantity' => (int) $i['quantity']],
            array_values($this->validated('items')),
        );
    }
}
