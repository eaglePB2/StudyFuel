<?php

namespace App\Enums;

use Illuminate\Http\JsonResponse;

/**
 * Every machine-readable error `code` of the API (docs/api/auth-v1.md), with its status and fallback message.
 */
enum ApiError: string
{
    case Unauthenticated = 'unauthenticated';
    case AccountDeactivated = 'account_deactivated';
    case EmailUnverified = 'email_unverified';
    case InvalidCredentials = 'invalid_credentials';
    case InvalidCode = 'invalid_code';
    case CodeExpired = 'code_expired';
    case TooManyAttempts = 'too_many_attempts';
    case Throttled = 'throttled';
    case NotFound = 'not_found';
    case Forbidden = 'forbidden';
    case CartInvalid = 'cart_invalid';
    case OrderExpired = 'order_expired';
    case OrderNotPayable = 'order_not_payable';
    case OutOfStock = 'out_of_stock';
    case SlotUnavailable = 'slot_unavailable';
    case PaymentDeclined = 'payment_declined';
    case PaymentRefunded = 'payment_refunded';
    case AmountTooSmall = 'amount_too_small';
    case PaymentGatewayError = 'payment_gateway_error';
    case OrderNotCollected = 'order_not_collected';
    case InvalidTransition = 'invalid_transition'; // partner advance and the dev hook
    case AlreadyCollected = 'already_collected'; // partner handover (docs/api/partner-orders-v1.md)

    public function status(): int
    {
        return match ($this) {
            self::Unauthenticated => 401,
            self::AccountDeactivated, self::EmailUnverified, self::Forbidden => 403,
            self::NotFound => 404,
            self::Throttled => 429,
            self::PaymentGatewayError => 502,
            default => 422,
        };
    }

    public function message(): string
    {
        return match ($this) {
            self::Unauthenticated => 'Unauthenticated.',
            self::AccountDeactivated => 'This account has been deactivated.',
            self::EmailUnverified => 'Your email address is not verified.',
            self::InvalidCredentials => 'The email or password is incorrect.',
            self::InvalidCode => 'The code is incorrect.',
            self::CodeExpired => 'The code has expired. Request a new one.',
            self::TooManyAttempts => 'Too many wrong attempts. Request a new code.',
            self::Throttled => 'Too many requests. Try again later.',
            self::NotFound => 'Not found.',
            self::Forbidden => 'This action is not available to your account.',
            self::CartInvalid => 'Your cart cannot be ordered as it is.',
            self::OrderExpired => 'This order has expired. Place a new order.',
            self::OrderNotPayable => 'This order can no longer be paid.',
            self::OutOfStock => 'An item in your order is out of stock. You were not charged.',
            self::SlotUnavailable => 'That pickup time is no longer available. Pick another.',
            self::PaymentDeclined => 'The payment was not approved or was declined. Try again.',
            self::PaymentRefunded => 'This order could no longer be completed, so your payment has been refunded in full.',
            self::AmountTooSmall => 'This order is below the minimum the payment service can charge. Add something to it.',
            self::PaymentGatewayError => 'The payment service is unavailable. Try again.',
            self::OrderNotCollected => 'You can rate an item once the order is collected.',
            self::InvalidTransition => 'That status change is not allowed.',
            self::AlreadyCollected => 'This order has already been handed over.',
        };
    }

    /**
     * @param  array<string, mixed>  $extra
     * @param  array<string, string>  $headers
     */
    public function response(array $extra = [], array $headers = []): JsonResponse
    {
        return response()->json(
            ['message' => $this->message(), 'code' => $this->value] + $extra,
            $this->status(),
            $headers,
        );
    }
}
