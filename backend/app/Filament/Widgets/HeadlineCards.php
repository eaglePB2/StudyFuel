<?php

namespace App\Filament\Widgets;

use App\Filament\Resources\Orders\OrderResource;
use App\Services\PlatformSales;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;
use Livewire\Attributes\Reactive;

/** Sales, orders, average order, active students, active stalls and refunds, each against the previous window. */
class HeadlineCards extends StatsOverviewWidget
{
    protected static bool $isLazy = false; // rendered with the page: one request, and the data is there for a test or a screenshot

    #[Reactive]
    public string $window = PlatformSales::DEFAULT;

    protected int|array|null $columns = ['default' => 1, 'sm' => 2, 'xl' => 6];

    protected ?string $pollingInterval = null;

    /** @return list<Stat> */
    protected function getStats(): array
    {
        $sales = new PlatformSales($this->window);
        $h = $sales->headline();
        $now = $h['current'];
        $before = $h['previous'];
        $rm = fn (int $sen) => 'RM '.OrderResource::rm($sen);

        return [
            $this->stat($sales, 'Sales', $rm($now['sales_sen']), $now['sales_sen'], $before['sales_sen'], 'sales'),
            $this->stat($sales, 'Orders', (string) $now['orders'], $now['orders'], $before['orders'], 'orders'),
            $this->stat($sales, 'Average order', $rm($now['average_order_sen']), $now['average_order_sen'], $before['average_order_sen'], 'orders'),
            $this->stat($sales, 'Active students', (string) $now['students'], $now['students'], $before['students'], 'active students'),
            $this->stat($sales, 'Active stalls (of '.$h['listed'].' listed)', (string) $now['stalls'], $now['stalls'], $before['stalls'], 'active stalls'),
            $this->stat($sales, 'Refunds', $now['refunds'].' ('.$rm($now['refund_sen']).')', $now['refunds'], $before['refunds'], 'refunds'),
        ];
    }

    private function stat(PlatformSales $sales, string $label, string $value, int $current, int $previous, string $noun): Stat
    {
        $change = $sales->compare($current, $previous, $noun);
        $stat = Stat::make($label, $value)->description($change['text']);

        return match ($change['trend']) { // text always says it; the arrow and colour only back it up
            'up' => $stat->descriptionIcon('heroicon-m-arrow-trending-up')->descriptionColor('success'),
            'down' => $stat->descriptionIcon('heroicon-m-arrow-trending-down')->descriptionColor('danger'),
            default => $stat->descriptionColor('gray'),
        };
    }
}
