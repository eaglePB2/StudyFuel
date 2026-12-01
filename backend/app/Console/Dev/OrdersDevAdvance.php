<?php

namespace App\Console\Dev;

use App\Enums\OrderStatus;
use App\Models\Order;
use Illuminate\Console\Command;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use LogicException;

/** Stand-in for the stall actions until PartnerFuel exists. Registered only in local/testing (AppServiceProvider). */
class OrdersDevAdvance extends Command
{
    protected $signature = 'orders:dev-advance {code : Order code, e.g. SF-7K3Q9P} {status : preparing, ready or collected}';

    protected $description = 'Dev only: move a paid order forward (paid > preparing > ready > collected)';

    public function handle(): int
    {
        try {
            $order = Order::advanceByCode($this->argument('code'), OrderStatus::tryFrom($this->argument('status')));
        } catch (ModelNotFoundException) {
            return $this->refuse('No order with that code.');
        } catch (LogicException $e) {
            return $this->refuse($e->getMessage());
        }

        $this->info("{$order->code}: {$order->status->value}");

        return self::SUCCESS;
    }

    private function refuse(string $message): int
    {
        $this->error($message);

        return self::FAILURE;
    }
}
