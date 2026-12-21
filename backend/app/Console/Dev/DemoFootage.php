<?php

namespace App\Console\Dev;

use App\Enums\OrderStatus;
use App\Enums\Role;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\User;
use Carbon\CarbonImmutable;
use Database\Seeders\DemoFootageSeeder;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schema;

/**
 * Dev only: puts the fictional footage database (DemoFootageSeeder) into the start state of one demo-video shot.
 * Registered only in local/testing (AppServiceProvider). Refuses unless APP_ENV=local and DEMO_FOOTAGE_ALLOW=1.
 * `base` wipes the database (migrate:fresh) and refuses unless the database is empty or holds only @footage.example users;
 * every other state
 * only swaps the live orders, so states can be run again in any order. The last stdout line is one JSON object for the driver.
 */
class DemoFootage extends Command
{
    /** Steps of the demo-video script that need nothing but a clean database. */
    private const CLEAN = ['clean', 's01', 's02', 's03', 's04', 's08', 's12', 's13', 's14', 's15', 's17'];

    private const ORDER_STATES = ['s05', 's06', 's07', 's09', 's10', 's11', 's16'];

    /** Minutes since payment per status, so every stamp of the order is in the past. */
    private const AGE = ['paid' => 2, 'preparing' => 10, 'ready' => 15, 'collected' => 30];

    protected $signature = 'studyfuel:demo-footage {state : base, clean, s01..s17}';

    protected $description = 'Dev only: reset the fictional footage database to the start state of a demo-video shot';

    public function handle(): int
    {
        $state = $this->argument('state');
        if (! app()->environment('local') || env('DEMO_FOOTAGE_ALLOW') !== '1') {
            $this->error('Refused: needs APP_ENV=local and DEMO_FOOTAGE_ALLOW=1.');

            return self::FAILURE;
        }
        if ($state !== 'base' && ! in_array($state, [...self::CLEAN, ...self::ORDER_STATES], true)) {
            $this->error('Unknown state. Valid: base, '.implode(', ', [...self::CLEAN, ...self::ORDER_STATES]));

            return self::FAILURE;
        }

        if ($state === 'base') {
            if (! $this->wipeIsSafe()) {
                $this->error('Refused: this database holds users that are not @footage.example; `base` would wipe them.');

                return self::FAILURE;
            }
            Artisan::call('migrate:fresh', ['--force' => true]);
            app(DemoFootageSeeder::class)->run();
        } elseif (! User::where('email', DemoFootageSeeder::STUDENT_EMAIL)->exists()) {
            $this->error('The footage database is not there: run `base` first.');

            return self::FAILURE;
        }
        $state === 'base' || $this->clearLive();

        $this->line(json_encode((object) $this->build($state)));

        return self::SUCCESS;
    }

    /** True when there is no users table yet, or every user is a footage account. */
    private function wipeIsSafe(): bool
    {
        return ! Schema::hasTable('users') || ! User::where('email', 'not like', '%@footage.example')->exists();
    }

    /** The recording student's orders, and any live order at the recording stall; the history (collected, refunded) stays. */
    private function clearLive(): void
    {
        Order::where('user_id', $this->student()->id)->delete(); // lines, payments and ratings cascade
        Order::where('merchant_id', $this->banyan()->id)->whereNotIn('status', [OrderStatus::Collected->value, OrderStatus::Refunded->value])->delete();
    }

    /** @return array<string, mixed> */
    private function build(string $state): array
    {
        $history = fn (int $i) => User::where('role', Role::Student->value)->where('email', '!=', DemoFootageSeeder::STUDENT_EMAIL)->orderBy('id')->skip($i)->firstOrFail();

        $own = fn (OrderStatus $status, bool $token) => $this->summary($this->place($status, $this->student(), 0), $token);

        return match ($state) {
            's05' => $own(OrderStatus::Paid, true),
            's06' => $own(OrderStatus::Ready, true),
            's07' => $own(OrderStatus::Collected, false),
            's09' => ['codes' => array_map(fn (int $i) => $this->place(OrderStatus::Paid, $history($i), $i * 2)->code, [0, 1, 2])],
            's10' => $this->summary($this->place(OrderStatus::Preparing, $history(0), 0), false),
            's11' => $this->summary($this->place(OrderStatus::Ready, $history(0), 0), true),
            's16' => $this->summary($this->place(OrderStatus::Paid, $history(3), 1, true), false),
            default => [],
        };
    }

    /** @return array<string, string> */
    private function summary(Order $order, bool $token): array
    {
        return ['id' => $order->id, 'code' => $order->code] + ($token ? ['token' => $order->pickup_token] : []);
    }

    /** One order at Banyan Bites with two lines taken from `$offset` on the menu. */
    private function place(OrderStatus $status, User $user, int $offset, bool $capture = false): Order
    {
        $shop = $this->banyan();
        $foods = $shop->foods()->orderBy('id')->get();
        $lines = [[$foods[$offset % $foods->count()], 1], [$foods[($offset + 1) % $foods->count()], 2]];
        $paidAt = CarbonImmutable::now()->subMinutes(self::AGE[$status->value]); // shortcut: a collected order near midnight lands on the previous local day

        return DemoFootageSeeder::makeOrder($shop, $user, $lines, $status, $paidAt, $capture);
    }

    private function student(): User
    {
        return User::where('email', DemoFootageSeeder::STUDENT_EMAIL)->firstOrFail();
    }

    private function banyan(): Merchant
    {
        return Merchant::where('name', DemoFootageSeeder::BANYAN)->firstOrFail();
    }
}
