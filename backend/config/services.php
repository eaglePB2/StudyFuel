<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Third Party Services
    |--------------------------------------------------------------------------
    |
    | This file is for storing the credentials for third party services such
    | as Resend, Postmark, AWS, and more. This file provides the de facto
    | location for this type of information, allowing packages to have
    | a conventional file to locate the various service credentials.
    |
    */

    'postmark' => [
        'key' => env('POSTMARK_API_KEY'),
    ],

    'resend' => [
        'key' => env('RESEND_API_KEY'),
    ],

    'ses' => [
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION', 'us-east-1'),
    ],

    // Payment gateway (docs/api/checkout-v1.md): `stripe`, `paypal`, or `fake` (no network; local/testing only). No default: unset refuses checkout.
    'payment_driver' => env('PAYMENT_DRIVER'),

    'paypal' => [
        'mode' => env('PAYPAL_MODE', 'sandbox'), // sandbox | live
        'client_id' => env('PAYPAL_CLIENT_ID'),
        'client_secret' => env('PAYPAL_CLIENT_SECRET'),
    ],

    'stripe' => [
        'secret' => env('STRIPE_SECRET'), // sk_test_... (test mode) or sk_live_...
        'webhook_secret' => env('STRIPE_WEBHOOK_SECRET'), // whsec_...; empty = the webhook endpoint refuses everything
        'min_amount_sen' => (int) env('STRIPE_MIN_AMOUNT_SEN', 200), // Stripe's minimum charge in MYR (2.00); smaller orders are refused up front
    ],

    'slack' => [
        'notifications' => [
            'bot_user_oauth_token' => env('SLACK_BOT_USER_OAUTH_TOKEN'),
            'channel' => env('SLACK_BOT_USER_DEFAULT_CHANNEL'),
        ],
    ],

];
