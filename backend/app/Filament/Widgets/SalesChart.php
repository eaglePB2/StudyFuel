<?php

namespace App\Filament\Widgets;

use App\Filament\Resources\Orders\OrderResource;
use App\Services\PlatformSales;
use Filament\Widgets\ChartWidget;
use Illuminate\Contracts\Support\Htmlable;
use Illuminate\Support\HtmlString;
use Livewire\Attributes\Reactive;

/** Sales (RM) and orders per bucket: hourly for Today, daily else. Empty buckets are 0. */
class SalesChart extends ChartWidget
{
    protected static bool $isLazy = false; // rendered with the page: one request, and the data is there for a test or a screenshot

    #[Reactive]
    public string $window = PlatformSales::DEFAULT;

    protected ?string $heading = 'Sales over time';

    protected ?string $pollingInterval = null;

    protected ?string $maxHeight = '320px';

    protected int|string|array $columnSpan = 'full';

    protected function getType(): string
    {
        return 'line';
    }

    private ?PlatformSales $sales = null;

    /** @var list<array{start: \Carbon\CarbonImmutable, sales_sen: int, orders: int}>|null */
    private ?array $points = null;

    private function sales(): PlatformSales
    {
        return $this->sales ??= new PlatformSales($this->window);
    }

    /** @return list<array{start: \Carbon\CarbonImmutable, sales_sen: int, orders: int}> */
    private function points(): array
    {
        return $this->points ??= $this->sales()->series();
    }

    public function getDescription(): string|Htmlable|null
    {
        return array_sum(array_column($this->points(), 'orders')) === 0 ? 'No sales in this period yet' : null;
    }

    protected function getData(): array
    {
        $points = $this->points();
        $format = $this->sales()->range === 'today' ? 'H:i' : 'j M';

        return [
            'labels' => array_map(fn ($p) => $p['start']->format($format), $points),
            'datasets' => [
                ['label' => 'Sales (RM)', 'data' => array_map(fn ($p) => round($p['sales_sen'] / 100, 2), $points), 'yAxisID' => 'sales'],
                ['label' => 'Orders', 'data' => array_column($points, 'orders'), 'yAxisID' => 'orders', 'borderDash' => [6, 4]],
            ],
        ];
    }

    protected function getOptions(): array
    {
        $axis = fn (string $position, bool $grid) => ['type' => 'linear', 'position' => $position, 'beginAtZero' => true, 'grid' => ['drawOnChartArea' => $grid]];

        return ['scales' => ['sales' => $axis('left', true), 'orders' => $axis('right', false) + ['ticks' => ['precision' => 0]]]];
    }

    /** The canvas has no structure for a screen reader: say the totals and the peak in words (the table below has the exact numbers). */
    public function getChartAssistiveContent(): string|Htmlable|null
    {
        $points = $this->points();
        $sales = $this->sales();
        $total = array_sum(array_column($points, 'sales_sen'));
        $top = collect($points)->sortByDesc('sales_sen')->first();
        $period = $sales->range === 'today' ? 'today' : 'the last '.$sales->window->days.' days';
        $peak = $total === 0 ? '' : ', highest '.($sales->range === 'today' ? 'at '.$top['start']->format('H:i') : 'on '.$top['start']->format('l j M')).' at RM '.OrderResource::rm($top['sales_sen']);

        return new HtmlString(e('Sales over '.$period.': RM '.OrderResource::rm($total).' total'.$peak));
    }
}
