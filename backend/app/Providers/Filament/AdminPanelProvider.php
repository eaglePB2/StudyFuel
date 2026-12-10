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

/** AdminFuel at /admin (docs/admin/af-p1-accounts.md): Filament defaults, brand tokens only. */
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
            ->brandLogo('/brand/studyfuel-mark.svg')
            ->darkModeBrandLogo('/brand/studyfuel-mark-dark.svg')
            ->brandLogoHeight('2rem')
            ->favicon('/brand/studyfuel-mark.svg')
            ->darkMode()
            ->defaultAvatarProvider(InitialsAvatarProvider::class) // the stock one fetches from ui-avatars.com
            ->colors([
                // #004AAD at 600 (white text on it passes AA); the shades around it are tints and shades of the same blue.
                'primary' => [
                    50 => '#eef4ff', 100 => '#dbe7ff', 200 => '#bcd1ff', 300 => '#8fb2fb', 400 => '#5e8ef0', 500 => '#2f69d1',
                    600 => '#004AAD', 700 => '#003f94', 800 => '#00347a', 900 => '#002a63', 950 => '#001a40',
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
