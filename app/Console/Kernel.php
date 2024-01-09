<?php

namespace App\Console;

use App\Models\Product;
use App\Models\ToPay;
use Illuminate\Console\Scheduling\Schedule;
use Illuminate\Foundation\Console\Kernel as ConsoleKernel;

class Kernel extends ConsoleKernel
{
    /**
     * Define the application's command schedule.
     */
    protected function schedule(Schedule $schedule): void
    {
        // $schedule->command('inspire')->hourly();
        // App\Console\Kernel.php
        $schedule->call(function () {
            // Perform the action for orders older than 5 minutes
            ToPay::where('created_at', '<=', now()->subMinutes(5))
                ->where('status', null)
                ->where('is_paid', false)
                ->each(function ($topay) {
                    if ($topay->status == null && $topay->is_paid == false) {
                        $topay->status = false;
                        $topay->save();

                        $product = Product::find($topay->product_id);
                        $product->quantity = $product->quantity + $topay->product_quantity;
                        $product->save();
                    }
                });
        })->everyMinute();
    }

    /**
     * Register the commands for the application.
     */
    protected function commands(): void
    {
        $this->load(__DIR__ . '/Commands');

        require base_path('routes/console.php');
    }
}
