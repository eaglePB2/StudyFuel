<?php

namespace App\Filament\Pages;

use App\Filament\Widgets\HeadlineCards;
use App\Filament\Widgets\SalesChart;
use App\Filament\Widgets\StallsTable;
use App\Services\PlatformSales;
use Filament\Pages\Dashboard as BaseDashboard;
use Filament\Schemas\Components\Component;
use Filament\Schemas\Components\View;
use Filament\Schemas\Schema;
use Livewire\Attributes\Url;

/** The panel home (docs/admin/af-p4-dashboard.md): platform sales for one window, kept in `?window=`. Every admin can see it. */
class Dashboard extends BaseDashboard
{
    protected static ?string $title = 'Dashboard';

    #[Url]
    public string $window = PlatformSales::DEFAULT;

    public function getWidgets(): array
    {
        return [HeadlineCards::class, SalesChart::class, StallsTable::class];
    }

    public function getColumns(): int
    {
        return 1;
    }

    public function getWidgetData(): array
    {
        return ['window' => $this->activeWindow()];
    }

    /** The window in use: an unknown value falls back to 7 days. */
    public function activeWindow(): string
    {
        return (new PlatformSales($this->window))->range;
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            View::make('filament.pages.window-switcher'),
            $this->getWidgetsContentComponent(),
        ]);
    }
}
