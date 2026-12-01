<?php

namespace App\Console\Dev;

use App\Enums\OrderStatus;
use App\Models\Order;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

/** Stand-in for the stall actions until PartnerFuel exists. Registered only in local/testing (AppServiceProvider). */
class OrdersDevAdvance extends Command
{
    protected $signature = 'orders:dev-advance {code : Order code, e.g. SF-7K3Q9P} {status : preparing, ready or collected}';

    protected $description = 'Dev only: move a paid order forward (paid > preparing > ready > collected)';

    public function handle(): int
    {
        $to = OrderStatus::tryFrom($this->argument('status'));

        return DB::transaction(function () use ($to) {
            $order = Order::query()->where('code', $this->argument('code'))->lockForUpdate()->first();

            return match (true) {
                $order === null => $this->refuse('No order with that code.'),
                $to === null || ! $to->isPaidOrLater() => $this->refuse('Status must be preparing, ready or collected.'),
                ! $order->status->canAdvanceTo($to) => $this->refuse("Cannot move an order from {$order->status->value} to {$to->value}."),
                default => $this->advance($order, $to),
            };
        });
    }

    private function advance(Order $order, OrderStatus $to): int
    {
        $this->info("{$order->code}: {$order->status->value} -> {$to->value}");
        $order->advanceTo($to);

        return self::SUCCESS;
    }

    private function refuse(string $message): int
    {
        $this->error($message);

        return self::FAILURE;
    }
}
