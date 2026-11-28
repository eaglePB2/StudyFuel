<?php

return [

    /*
    | University email domains allowed to self-register as students.
    | Comma-separated in STUDYFUEL_STUDENT_EMAIL_DOMAINS; normalised to a
    | lowercase list with blanks dropped. Enforced at registration (phase P2).
    */
    'allowed_student_email_domains' => array_values(array_filter(array_map(
        fn (string $domain) => strtolower(trim($domain)),
        explode(',', (string) env('STUDYFUEL_STUDENT_EMAIL_DOMAINS', '')),
    ))),

];
