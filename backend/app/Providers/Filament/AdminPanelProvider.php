<?php

namespace App\Providers\Filament;

use App\Filament\Pages\Auth\Login;
use App\Filament\Pages\Dashboard;
use App\Filament\Support\InitialsAvatarProvider;
use Filament\Http\Middleware\Authenticate;
use Filament\Http\Middleware\AuthenticateSession;
use Filament\Http\Middleware\DisableBladeIconComponents;
use Filament\Http\Middleware\DispatchServingFilamentEvent;
use Filament\Panel;
use Filament\PanelProvider;
use Filament\Support\Facades\FilamentTimezone;
use Filament\Support\Facades\FilamentView;
use Filament\View\PanelsRenderHook;
use Illuminate\Cookie\Middleware\AddQueuedCookiesToResponse;
use Illuminate\Cookie\Middleware\EncryptCookies;
use Illuminate\Foundation\Http\Middleware\PreventRequestForgery;
use Illuminate\Routing\Middleware\SubstituteBindings;
use Illuminate\Session\Middleware\StartSession;
use Illuminate\View\Middleware\ShareErrorsFromSession;

/** AdminFuel at /admin (docs/admin/af-p1-accounts.md): Filament defaults, AdminFuel logo and teal primary (brand/README.md). */
class AdminPanelProvider extends PanelProvider
{
    public function boot(): void
    {
        FilamentTimezone::set(config('studyfuel.timezone'));

        // Filament's placeholder text is gray-400 (light) / gray-500 (dark), 2.6:1 and 2.7:1 (AF-P2-CORE-001).
        // Use the text shades instead: gray-600 on light (7.8:1 on white), gray-400 on dark (5.4:1 on #2a2a2a).
        FilamentView::registerRenderHook(
            PanelsRenderHook::HEAD_END,
            fn (): string => '<style>.fi-ta-placeholder,.fi-in-placeholder{color:var(--gray-600)}'
                .'.dark .fi-ta-placeholder,.dark .fi-in-placeholder{color:var(--gray-400)}</style>',
        );
    }

    public function panel(Panel $panel): Panel
    {
        return $panel
            ->default()
            ->id('admin')
            ->path('admin')
            ->authGuard('web')
            ->login(Login::class) // Filament's limiter, 5 attempts a minute (off only locally, see Login). No self-service reset: admins get an invite link.
            ->brandName('AdminFuel')
            // AdminFuel's own logo (brand/svg/adminfuel-*). Cyan and red stay in the logo; the UI colours are below.
            // Two one-line files: the cyan fails 3:1 on the white topbar, so light mode gets a darkened cyan
            // (adminfuel-wordmark-line-on-light.svg, tools/brand_variants.py); dark mode keeps the original.
            ->brandLogo('/brand/adminfuel-wordmark-line-on-light.svg')
            ->darkModeBrandLogo('/brand/adminfuel-wordmark-line.svg')
            ->brandLogoHeight('2rem')
            ->favicon('/brand/adminfuel-mark.svg')
            ->darkMode()
            ->defaultAvatarProvider(InitialsAvatarProvider::class) // the stock one fetches from ui-avatars.com
            ->colors([
                // The logo cyan #5CE1E6 is 1.57:1 with white text, so the UI primary is a teal of the same hue, darkened:
                // 500 #148185 is 4.66:1 with white (dark-mode buttons), 600 #126F73 is 5.92:1 (light-mode buttons and links).
                // 400 #38DAE0 carries links on dark surfaces. Danger stays Filament's red: the logo red is not a UI colour.
                'primary' => [
                    50 => '#EDFCFC', 100 => '#D7F8F9', 200 => '#AFF0F3', 300 => '#7AE7EB', 400 => '#38DAE0', 500 => '#148185',
                    600 => '#126F73', 700 => '#0F5E61', 800 => '#0C4D50', 900 => '#0A4042', 950 => '#062728',
                ],
                // #7ED957 at 400, for success states only; 600 and up are dark enough to carry text on the light tints.
                'success' => [
                    50 => '#f3fbee', 100 => '#e2f6d6', 200 => '#c6ecb0', 300 => '#a3e082', 400 => '#7ED957', 500 => '#3a9423',
                    600 => '#2c7a1d', 700 => '#25651a', 800 => '#205119', 900 => '#1c4317', 950 => '#0c2509',
                ],
                // #808080 is a brand token, not a text colour (it fails 4.5:1 on white and on dark surfaces).
                // 400 is the secondary text on dark surfaces (4.5:1 on #2a2a2a), 500/600 on light (4.5:1 on white).
                'gray' => [
                    50 => '#f9f9f9', 100 => '#f1f1f1', 200 => '#e3e3e3', 300 => '#cfcfcf', 400 => '#a1a1a1', 500 => '#6b6b6b',
                    600 => '#525252', 700 => '#404040', 800 => '#2e2e2e', 900 => '#1f1f1f', 950 => '#121212',
                ],
            ])
            ->navigationGroups(['Accounts', 'Catalogue', 'Sales', 'System'])
            ->pages([Dashboard::class])
            ->discoverResources(in: app_path('Filament/Resources'), for: 'App\Filament\Resources')
            ->middleware([
                EncryptCookies::class,
                AddQueuedCookiesToResponse::class,
                StartSession::class,
                AuthenticateSession::class,
                ShareErrorsFromSession::class,
                PreventRequestForgery::class,
                SubstituteBindings::class,
                DisableBladeIconComponents::class,
                DispatchServingFilamentEvent::class,
            ])
            ->authMiddleware([Authenticate::class]);
    }
}
