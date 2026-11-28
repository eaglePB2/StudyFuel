<?php

it('exposes a normalised list of allowed student email domains', function () {
    // config/studyfuel.php is evaluated at boot, so re-evaluate the file with a crafted env value.
    $name = 'STUDYFUEL_STUDENT_EMAIL_DOMAINS';
    $before = [getenv($name), $_ENV[$name] ?? null, $_SERVER[$name] ?? null];
    putenv("$name= Uni.EDU ,, student.example.edu ");
    $_ENV[$name] = $_SERVER[$name] = ' Uni.EDU ,, student.example.edu ';

    try {
        $config = require config_path('studyfuel.php');
    } finally {
        $before[0] === false ? putenv($name) : putenv("$name={$before[0]}");
        foreach (['_ENV' => 1, '_SERVER' => 2] as $bag => $i) {
            $before[$i] === null ? $GLOBALS[$bag][$name] = null : $GLOBALS[$bag][$name] = $before[$i];
            if ($before[$i] === null) {
                unset($GLOBALS[$bag][$name]);
            }
        }
    }

    expect($config['allowed_student_email_domains'])->toBe(['uni.edu', 'student.example.edu']);
});

it('is configured from the environment by default', function () {
    expect(config('studyfuel.allowed_student_email_domains'))->toBe(['student.example.edu']);
});
