<?php

return [

    /*
    | University email domains allowed to self-register as students.
    | Comma-separated in STUDYFUEL_STUDENT_EMAIL_DOMAINS; normalised to a
    | lowercase list with blanks dropped and a leading `*.` / `.` or trailing `.`
    | stripped (each entry already admits its subdomains). Enforced at registration (phase P2).
    */
    'allowed_student_email_domains' => array_values(array_filter(array_map(
        fn (string $domain) => trim(strtolower(trim($domain)), '.*'),
        explode(',', (string) env('STUDYFUEL_STUDENT_EMAIL_DOMAINS', '')),
    ))),

    /*
    | Timezone of the campus. Opening hours are wall-clock times in this zone
    | (merchant_hours has no zone), so `is_open_now` is computed here (phase P3).
    */
    'timezone' => env('STUDYFUEL_TIMEZONE', 'Asia/Kuala_Lumpur'),

    /*
    | Ordering rules (docs/api/checkout-v1.md). No new order within `order_cutoff_minutes` of a stall closing or
    | starting its break; an order is ready `prep_minutes` after payment; an unpaid order expires after `order_ttl_minutes`.
    */
    'order_cutoff_minutes' => (int) env('STUDYFUEL_ORDER_CUTOFF_MINUTES', 30),
    'prep_minutes' => (int) env('STUDYFUEL_PREP_MINUTES', 30),
    'order_ttl_minutes' => (int) env('STUDYFUEL_ORDER_TTL_MINUTES', 15),

    // Foods at or below this stock are "low" (docs/api/partner-menu-v1.md).
    'low_stock_threshold' => (int) env('STUDYFUEL_LOW_STOCK_THRESHOLD', 5),

    /*
    | Password of the local demo super admin admin@studyfuel.test (DatabaseSeeder, local and testing only).
    | Unset = the seeder skips that account; there is no default password.
    */
    'admin_demo_password' => env('ADMIN_DEMO_PASSWORD'),

    // Student that the dev-only POST /dev/partner/demo-order creates. The demo-footage stack sets it to @footage.example.
    'dev_demo_student_email' => env('DEV_DEMO_STUDENT_EMAIL', 'demo-student@studyfuel.test'),

    /*
    | Filament's admin login limiter (5 attempts a minute). Only APP_ENV=local may turn it off, for Playwright
    | runs that sign in many times (App\Filament\Pages\Auth\Login). Every other environment ignores this.
    */
    'admin_login_throttle' => (bool) env('ADMIN_LOGIN_THROTTLE', true),

];
