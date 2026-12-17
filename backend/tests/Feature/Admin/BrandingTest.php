<?php

use Filament\Facades\Filament;

/** WCAG contrast of two #rrggbb colours. */
function contrastRatio(string $a, string $b): float
{
    $lum = function (string $hex): float {
        [$r, $g, $bl] = array_map(
            fn ($c) => ($c = hexdec($c) / 255) <= 0.03928 ? $c / 12.92 : (($c + 0.055) / 1.055) ** 2.4,
            str_split(ltrim($hex, '#'), 2),
        );

        return 0.2126 * $r + 0.7152 * $g + 0.0722 * $bl;
    };
    [$hi, $lo] = [max($lum($a), $lum($b)), min($lum($a), $lum($b))];

    return ($hi + 0.05) / ($lo + 0.05);
}

it('uses the AdminFuel logo and favicon, and ships them as vector files without a raster', function () {
    $panel = Filament::getPanel('admin');

    expect($panel->getBrandLogo())->toBe('/brand/adminfuel-wordmark-line-on-light.svg')
        ->and($panel->getDarkModeBrandLogo())->toBe('/brand/adminfuel-wordmark-line.svg')
        ->and($panel->getFavicon())->toBe('/brand/adminfuel-mark.svg');

    foreach (['adminfuel-wordmark-line-on-light.svg', 'adminfuel-wordmark-line.svg', 'adminfuel-mark.svg'] as $file) {
        $svg = file_get_contents(public_path("brand/$file"));
        expect($svg)->toContain('<title>')->toContain('viewBox=')
            ->not->toContain('<image')->not->toContain('data:image')->not->toContain('<rect fill="#fff')
            ->not->toContain('<text');
    }
});

it('ships the logos as one line (no subtitle row under the letters)', function () {
    foreach (['adminfuel-wordmark-line-on-light.svg', 'adminfuel-wordmark-line.svg'] as $file) {
        preg_match('/viewBox="\S+ \S+ (\S+) (\S+)"/', file_get_contents(public_path("brand/$file")), $m);
        expect((float) $m[2] / (float) $m[1])->toBeLessThan(0.25, $file);
    }
});

it('keeps every flat colour of each wordmark at 3:1 on its topbar (white in light mode, Filament gray-900 #1F1F1F in dark)', function () {
    foreach (['adminfuel-wordmark-line-on-light.svg' => '#FFFFFF', 'adminfuel-wordmark-line.svg' => '#1F1F1F'] as $file => $bg) {
        preg_match_all('/fill="(#[0-9A-Fa-f]{6})"/', file_get_contents(public_path("brand/$file")), $m);
        expect($m[1])->not->toBeEmpty();
        foreach (array_unique($m[1]) as $hex) {
            expect(contrastRatio($hex, $bg))->toBeGreaterThanOrEqual(3.0, "$hex in $file on $bg");
        }
    }
});

it('keeps white text on the teal primary at AA, and leaves danger as Filament\'s red', function () {
    $colors = Filament::getPanel('admin')->getColors();

    // 600 carries light-mode buttons and links, 500 the dark-mode buttons (Filament puts white text on both).
    foreach ([500, 600] as $shade) {
        expect(contrastRatio('#FFFFFF', $colors['primary'][$shade]))->toBeGreaterThanOrEqual(4.5);
    }
    // 400 is the link colour on dark surfaces (the panel's gray-800 is #2e2e2e).
    expect(contrastRatio($colors['primary'][400], '#2e2e2e'))->toBeGreaterThanOrEqual(4.5);
    expect($colors)->not->toHaveKey('danger');
});

it('serves the login page with the AdminFuel logo', function () {
    $this->get('/admin/login')->assertOk()
        ->assertSee('/brand/adminfuel-wordmark-line-on-light.svg', false)
        ->assertSee('/brand/adminfuel-wordmark-line.svg', false)
        ->assertSee('/brand/adminfuel-mark.svg', false)
        ->assertDontSee('/brand/studyfuel-mark.svg', false);
});
