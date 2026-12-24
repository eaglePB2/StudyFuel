<?php

/** config/studyfuel.php is evaluated at boot, so re-evaluate the file with a crafted env value. */
function domainsFromEnv(string $value): array
{
    $name = 'STUDYFUEL_STUDENT_EMAIL_DOMAINS';
    $before = [getenv($name), $_ENV[$name] ?? null, $_SERVER[$name] ?? null];
    putenv("$name=$value");
    $_ENV[$name] = $_SERVER[$name] = $value;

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

    return $config['allowed_student_email_domains'];
}

it('exposes a normalised list of allowed student email domains', function () {
    expect(domainsFromEnv(' Uni.EDU ,, student.example.edu '))->toBe(['uni.edu', 'student.example.edu']);
});

it('strips a leading wildcard or dot and a trailing dot from an entry, and drops entries that are only dots', function () {
    expect(domainsFromEnv('*.utm.my, .ukm.my ,upm.my., ., *.'))->toBe(['utm.my', 'ukm.my', 'upm.my']);
});

it('is configured from the environment by default', function () {
    expect(config('studyfuel.allowed_student_email_domains'))->toBe(['student.example.edu']);
});
