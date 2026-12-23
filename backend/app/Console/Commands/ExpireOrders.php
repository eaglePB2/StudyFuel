<?php

namespace App\Console\Commands;

use App\Enums\OrderStatus;
use App\Models\Order;
use Illuminate\Console\Command;

class ExpireOrders extends Command
{
    protected $signature = 'orders:expire';

    protected $description = 'Mark unpaid, uncharged orders past their expiry as expired';

    public function handle(): int
    {
        $this->info('Expired '.Order::query()->expirable()->update(['status' => OrderStatus::Expired]).' order(s).');

        return self::SUCCESS;
    }
}
