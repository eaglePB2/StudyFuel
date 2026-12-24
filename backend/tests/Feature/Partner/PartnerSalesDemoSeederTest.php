<?php

use App\Models\Food;
use App\Models\FoodRating;
use App\Models\Merchant;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Payment;
use App\Models\User;
use Database\Seeders\BrowseDemoSeeder;
use Database\Seeders\PartnerSalesDemoSeeder;

beforeEach(function () {
    salesNow();
    $this->seed(BrowseDemoSeeder::class);
    $this->demo = fn () => User::where('email', 'sales-demo-student@studyfuel.test')->firstOrFail();
});

function demoFigures(User $student): array
{
    $orders = Order::where('user_id', $student->id);

    return [
        'orders' => $orders->count(), 'items' => OrderItem::whereIn('order_id', $orders->pluck('id'))->count(),
        'ratings' => FoodRating::where('user_id', $student->id)->count(), 'revenue' => (int) $orders->sum('total_sen'),
        // First and last paid_at: if this test ever flakes again, the diff says at once whether the clock window or the random stream moved (SF-P4-CHKO-153).
        'first' => $orders->min('paid_at'), 'last' => $orders->max('paid_at'),
    ];
}

it('creates the verified demo shopper and about 35 days of collected orders', function () {
    $this->seed(PartnerSalesDemoSeeder::class);
    $student = ($this->demo)();
    $orders = Order::where('user_id', $student->id)->get();

    expect($student->name)->toBe('Demo Shopper')->and($student->email_verified_at)->not->toBeNull()
        ->and($orders->pluck('merchant_id')->unique()->all())->toBe([Merchant::where('name', 'Kopi Corner (demo)')->value('id')])
        ->and($orders->every(fn ($o) => $o->status->value === 'collected' && $o->paid_at !== null && $o->paid_at->lte(now())))->toBeTrue()
        ->and($orders->min('paid_at')->lte(now()->subDays(33)))->toBeTrue()
        ->and(demoFigures($student)['ratings'])->toBe(15)
        ->and(FoodRating::whereNotNull('comment')->count())->toBeGreaterThan(0)
        ->and(Payment::count())->toBe(0);
});

it('copies prices, leaves stock alone and keeps the lines consistent', function () {
    $stock = Food::pluck('stock', 'id')->all();
    $this->seed(PartnerSalesDemoSeeder::class);

    expect(Food::pluck('stock', 'id')->all())->toBe($stock);
    expect(OrderItem::count())->toBeGreaterThan(100);
    foreach (OrderItem::with('food')->limit(50)->get() as $line) {
        expect($line->unit_price_sen)->toBe($line->food->price_sen)->and($line->line_total_sen)->toBe($line->unit_price_sen * $line->quantity);
    }
});

it('is idempotent: a second run gives the same counts and revenue', function () {
    $this->seed(PartnerSalesDemoSeeder::class);
    $first = demoFigures(($this->demo)());
    $this->seed(PartnerSalesDemoSeeder::class);

    expect(demoFigures(($this->demo)()))->toBe($first)->and(User::where('email', 'sales-demo-student@studyfuel.test')->count())->toBe(1);
});

it('refuses to run outside local and testing', function () {
    $this->app['env'] = 'production';

    expect(fn () => (new PartnerSalesDemoSeeder)->run())->toThrow(RuntimeException::class, 'only runs when APP_ENV is local or testing');
    expect(Order::count())->toBe(0);
});

it('is not called from DatabaseSeeder', function () {
    expect(file_get_contents(database_path('seeders/DatabaseSeeder.php')))->not->toContain('PartnerSalesDemoSeeder');
});
