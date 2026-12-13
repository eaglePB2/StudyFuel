<?php

namespace Database\Seeders;

use App\Enums\OrderStatus;
use App\Enums\Role;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\User;
use App\Support\OrderCode;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use RuntimeException;

/**
 * Dev-only (docs/api/pickup-slots-v1.md): a few paid, preparing and ready orders at "Kopi Corner (demo)" with pickup slots
 * relative to now, plus one slot filled to the shop's capacity. Run by hand after BrowseDemoSeeder; idempotent (rebuilds the
 * demo shopper's orders). Ignores opening hours: slots start 30 minutes ahead on the 15-minute grid, whatever the time.
 */
class PickupSlotsDemoSeeder extends Seeder
{
    private const EMAIL = 'slots-demo-student@studyfuel.test';

    public function run(): void
    {
        if (! app()->environment(['local', 'testing'])) {
            throw new RuntimeException('PickupSlotsDemoSeeder only runs when APP_ENV is local or testing.');
        }

        $shop = Merchant::query()->where('name', 'Kopi Corner (demo)')->first()
            ?? throw new RuntimeException('Run BrowseDemoSeeder first: "Kopi Corner (demo)" does not exist.');
        $food = $shop->foods()->where('is_active', true)->orderBy('id')->firstOrFail();

        DB::transaction(function () use ($shop, $food) {
            $ahead = CarbonImmutable::now()->addMinutes(config('studyfuel.prep_minutes'))->getTimestamp();
            $first = CarbonImmutable::createFromTimestampUTC(intdiv($ahead + 899, 900) * 900); // next 15-minute boundary, stored as UTC
            Order::query()->where('user_id', $this->student()->id)->delete(); // lines cascade

            foreach ([OrderStatus::Paid, OrderStatus::Preparing, OrderStatus::Ready] as $i => $status) {
                $this->order($shop, $food, $status, $first->addMinutes(15 * $i));
            }
            for ($n = 0; $n < $shop->slot_capacity; $n++) { // the full slot
                $this->order($shop, $food, OrderStatus::Paid, $first->addMinutes(60));
            }
        });
    }

    private function order(Merchant $shop, $food, OrderStatus $status, CarbonImmutable $slot): void
    {
        $now = now();
        $order = Order::query()->create([
            'code' => OrderCode::unique(), 'user_id' => $this->student()->id, 'merchant_id' => $shop->id, 'status' => $status,
            'total_sen' => $food->price_sen, 'expires_at' => $now->addMinutes(config('studyfuel.order_ttl_minutes')),
            'paid_at' => $now, 'pickup_at' => $slot, 'pickup_token' => Order::newPickupToken(),
            'preparing_at' => $status === OrderStatus::Paid ? null : $now,
            'marked_ready_at' => $status === OrderStatus::Ready ? $now : null,
        ]);
        $order->items()->create(['food_id' => $food->id, 'name' => $food->name, 'unit_price_sen' => $food->price_sen, 'quantity' => 1, 'line_total_sen' => $food->price_sen]);
    }

    private function student(): User
    {
        $student = User::firstOrNew(['email' => self::EMAIL]);
        if (! $student->exists) {
            $student->forceFill(['name' => 'Slot Shopper', 'role' => Role::Student, 'password' => Str::random(40)]);
        }
        $student->forceFill(['email_verified_at' => $student->email_verified_at ?? now()])->save();

        return $student;
    }
}
