<?php

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\MerchantHour;
use App\Models\Order;
use App\Models\Payment;
use App\Models\User;
use App\Payments\PaymentGateway;
use App\Services\PickupSlots;
use Carbon\CarbonImmutable;

const SLOT_QUOTE = '/api/v1/checkout/quote';

/** A slot of 2026-11-30 at the campus-local time, as UTC for the DB columns. */
function slotAt(string $time): CarbonImmutable
{
    return CarbonImmutable::parse("2026-11-30 {$time}", 'Asia/Kuala_Lumpur')->utc();
}

/** Slot start times (HH:MM, campus time) of a quote response. */
function quotedSlots(object $test, $shop, ?array $headers = null): array
{
    $food = mkFood($shop);
    $json = $test->postJson(SLOT_QUOTE, cartBody($shop, [[$food, 1]]), $headers ?? browseHeaders())->assertOk()->json('data.slots');

    return array_map(fn ($s) => substr($s['pickup_at'], 11, 5), $json);
}

/** Puts an order in `$status` into the slot at `$time` of the shop. */
function slotted(object $shop, string $time, OrderStatus $status = OrderStatus::Paid, array $attrs = []): Order
{
    return mkOrder(User::factory()->create(), $status, ['pickup_at' => slotAt($time)] + $attrs, mkFood($shop));
}

describe('grid', function () {
    it('lists nothing before opening', function () {
        freezeAt('05:00:00');
        expect(quotedSlots($this, mkOpenShop()))->toBe([]);
    });

    it('starts at the next 15 minute boundary at or after now + prep and ends at closing', function () {
        freezeAt('20:40:00');
        $slots = quotedSlots($this, mkOpenShop(['name' => 'A (demo)']), null); // closing_soon would block: 80 min left is fine
        expect($slots)->toBe(['21:15', '21:30', '21:45', '22:00']);
    });

    it('rounds a mid-day now up, and keeps an exact boundary', function (string $now, string $first) {
        freezeAt($now);
        expect(quotedSlots($this, mkOpenShop())[0])->toBe($first);
    })->with([['10:00:00', '10:30'], ['10:00:01', '10:45'], ['10:07:30', '10:45'], ['10:15:00', '10:45'], ['10:16:00', '11:00']]);

    it('skips slots inside the break but allows the one at its end', function () {
        freezeAt('09:00:00');
        $shop = mkOpenShop([], ['break_starts_at' => '11:00', 'break_ends_at' => '12:00']);
        $slots = quotedSlots($this, $shop);
        expect($slots)->toContain('10:45', '12:00')->not->toContain('11:00', '11:15', '11:45');
    });

    it('lists nothing near closing, after closing, when paused, without hours today or inactive', function () {
        freezeAt('21:45:00'); // 15 min left: closing_soon
        expect(quotedSlots($this, mkOpenShop(['name' => 'A (demo)'])))->toBe([]);
        freezeAt('22:30:00');
        expect(quotedSlots($this, mkOpenShop(['name' => 'B (demo)'])))->toBe([]);
        freezeAt('10:00:00');
        expect(quotedSlots($this, mkOpenShop(['name' => 'C (demo)', 'paused_at' => now()])))->toBe([]);
        expect(quotedSlots($this, mkOpenShop(['name' => 'D (demo)', 'is_active' => false])))->toBe([]);
        $noHours = mkShop(['name' => 'E (demo)']);
        MerchantHour::factory()->create(['merchant_id' => $noHours->id, 'weekday' => 2]);
        expect(quotedSlots($this, $noHours))->toBe([]);
    });

    it('is pure grid logic from hours alone', function () {
        $row = (object) ['weekday' => 1, 'opens_at' => '08:00', 'closes_at' => '11:00', 'break_starts_at' => null, 'break_ends_at' => null];
        $slots = PickupSlots::gridFor([$row], CarbonImmutable::parse('2026-11-30 09:50:00', 'Asia/Kuala_Lumpur'));
        expect(array_map(fn ($s) => $s->format('H:i'), $slots))->toBe(['10:30', '10:45', '11:00']);
    });
});

describe('capacity', function () {
    beforeEach(function () {
        freezeAt('10:00:00');
        $this->shop = mkOpenShop(['slot_capacity' => 1]);
    });

    it('counts the places per status', function (OrderStatus $status, bool $counts) {
        slotted($this->shop, '10:30', $status);
        $slot = collect($this->postJson(SLOT_QUOTE, cartBody($this->shop, [[mkFood($this->shop), 1]]), browseHeaders())->json('data.slots'))->first();

        expect($slot['available'])->toBe(! $counts);
    })->with([
        [OrderStatus::PendingPayment, true], [OrderStatus::Paid, true], [OrderStatus::Preparing, true], [OrderStatus::Ready, true],
        [OrderStatus::Collected, false], [OrderStatus::Refunded, false], [OrderStatus::Failed, false],
        [OrderStatus::Expired, false], [OrderStatus::Cancelled, false],
    ]);

    it('lets an expired pending order go but keeps a captured one', function () {
        $expired = slotted($this->shop, '10:30', OrderStatus::PendingPayment, ['expires_at' => now()->subMinute()]);
        expect(PickupSlots::occupied($this->shop->id, slotAt('10:30')))->toBe(0);

        Payment::factory()->create(['order_id' => $expired->id, 'status' => PaymentStatus::Captured, 'capture_id' => 'FAKE-CAP-1', 'captured_at' => now()]);
        expect(PickupSlots::occupied($this->shop->id, slotAt('10:30')))->toBe(1);
    });

    it('never counts ASAP orders and lists a full slot as unavailable', function () {
        mkPartnerOrder($this->shop, OrderStatus::Paid);
        slotted($this->shop, '10:45');
        $slots = $this->postJson(SLOT_QUOTE, cartBody($this->shop, [[mkFood($this->shop), 1]]), browseHeaders())->json('data.slots');

        expect($slots[0])->toBe(['pickup_at' => '2026-11-30T10:30:00+08:00', 'available' => true])
            ->and($slots[1]['available'])->toBeFalse();
    });
});

describe('create', function () {
    beforeEach(function () {
        freezeAt('10:00:00');
        $this->shop = mkOpenShop(['slot_capacity' => 1]);
        $this->food = mkFood($this->shop, ['stock' => 5]);
        $this->student = User::factory()->create();
    });

    function placeSlotted(object $test, ?string $at, ?User $student = null)
    {
        return $test->postJson('/api/v1/orders', cartBody($test->shop, [[$test->food, 1]]) + ['pickup_at' => $at], bearer($student ?? $test->student));
    }

    it('stores a valid slot (any offset) and shows it', function () {
        placeSlotted($this, '2026-11-30T02:30:00Z')->assertCreated()
            ->assertJsonPath('data.pickup_at', '2026-11-30T10:30:00+08:00')->assertJsonPath('data.ready_at', null);

        expect(Order::firstOrFail()->pickup_at->equalTo(slotAt('10:30')))->toBeTrue();
    });

    it('treats a null pickup_at as ASAP', function () {
        placeSlotted($this, null)->assertCreated()->assertJsonPath('data.pickup_at', null);
    });

    it('refuses an off-grid, past, break or full slot with a fresh quote, creating nothing', function (string $at) {
        slotted($this->shop, '11:00'); // makes 11:00 full
        $mine = mkOrder($this->student, OrderStatus::PendingPayment, ['expires_at' => now()->addMinutes(10)], $this->food);

        placeSlotted($this, $at)->assertUnprocessable()->assertJsonPath('code', 'slot_unavailable')
            ->assertJsonPath('quote.slots.0.pickup_at', '2026-11-30T10:30:00+08:00')->assertJsonPath('quote.can_order', true);

        expect(Order::count())->toBe(2)->and($mine->fresh()->status)->toBe(OrderStatus::PendingPayment);
    })->with(['2026-11-30T10:31:00+08:00', '2026-11-30T09:30:00+08:00', '2026-11-30T11:00:00+08:00', '2026-12-01T10:30:00+08:00']);

    it('is a field error for a malformed value', function () {
        placeSlotted($this, 'soon')->assertUnprocessable()->assertJsonValidationErrors('pickup_at');
    });

    it('lets a student replace their own pending order in a full slot', function () {
        placeSlotted($this, '2026-11-30T10:30:00+08:00')->assertCreated();
        placeSlotted($this, '2026-11-30T10:30:00+08:00')->assertCreated();

        expect(Order::where('status', OrderStatus::PendingPayment)->count())->toBe(1)
            ->and(Order::where('status', OrderStatus::Cancelled)->count())->toBe(1);
    });

    it('refuses the second student for the last place', function () {
        placeSlotted($this, '2026-11-30T10:30:00+08:00')->assertCreated();
        placeSlotted($this, '2026-11-30T10:30:00+08:00', User::factory()->create())->assertUnprocessable()->assertJsonPath('code', 'slot_unavailable');
    });

    // SF-P7-SLOT-001: FOR UPDATE would block the FOR KEY SHARE of every order insert for the stall while the gateway call runs.
    it('locks the merchant row FOR NO KEY UPDATE while checking, never FOR UPDATE', function () {
        $locks = [];
        DB::listen(function ($q) use (&$locks) {
            if (str_contains($q->sql, 'from "merchants"') && str_contains($q->sql, ' for ')) {
                $locks[] = $q->sql;
            }
        });
        placeSlotted($this, '2026-11-30T10:30:00+08:00')->assertCreated();

        expect($locks)->not->toBeEmpty();
        foreach ($locks as $sql) {
            expect($sql)->toContain('for no key update')->not->toContain('for update');
        }
    });
});

describe('capture', function () {
    beforeEach(function () {
        freezeAt('10:00:00');
        $this->shop = mkOpenShop(['slot_capacity' => 1]);
        $this->food = mkFood($this->shop, ['stock' => 5]);
        $this->student = User::factory()->create();
        $this->headers = bearer($this->student);
        $this->id = $this->postJson('/api/v1/orders', cartBody($this->shop, [[$this->food, 1]]) + ['pickup_at' => '2026-11-30T10:30:00+08:00'], $this->headers)
            ->assertCreated()->json('data.id');
        approveFakePayment($this->id);
    });

    it('pays a slotted order and reports the slot as ready_at', function () {
        $this->postJson("/api/v1/orders/{$this->id}/capture", [], $this->headers)->assertOk()
            ->assertJsonPath('data.status', 'paid')->assertJsonPath('data.ready_at', '2026-11-30T10:30:00+08:00');
    });

    it('fails the order without charging when the slot filled up meanwhile', function () {
        slotted($this->shop, '10:30'); // someone else took the only place

        $this->postJson("/api/v1/orders/{$this->id}/capture", [], $this->headers)->assertUnprocessable()
            ->assertJsonPath('code', 'slot_unavailable')->assertJsonMissingPath('quote');

        expect(app(PaymentGateway::class)->captureCalls)->toBe(0)
            ->and(Order::find($this->id)->status)->toBe(OrderStatus::Failed)
            ->and(Payment::where('order_id', $this->id)->first()->capture_id)->toBeNull();
    });

    it('fails the order without charging when the slot has passed', function () {
        Order::find($this->id)->update(['expires_at' => now()->addHour()]); // so it is the slot, not the TTL, that stops it
        freezeAt('10:30:00');

        $this->postJson("/api/v1/orders/{$this->id}/capture", [], $this->headers)->assertUnprocessable()->assertJsonPath('code', 'slot_unavailable');

        expect(app(PaymentGateway::class)->captureCalls)->toBe(0)->and(Order::find($this->id)->status)->toBe(OrderStatus::Failed);
    });

    it('finishes an already charged order paid even if the slot is full and passed', function () {
        slotted($this->shop, '10:30');
        Payment::where('order_id', $this->id)->update(['status' => PaymentStatus::Captured, 'capture_id' => 'FAKE-CAP-9', 'captured_at' => now()]);
        freezeAt('10:45:00');

        $this->postJson("/api/v1/orders/{$this->id}/capture", [], $this->headers)->assertOk()->assertJsonPath('data.status', 'paid');

        expect(app(PaymentGateway::class)->captureCalls)->toBe(0);
    });
});

describe('partner', function () {
    beforeEach(fn () => freezeAt('10:00:00'));

    it('shows pickup_at and sorts the active queue by effective ready time, then id', function () {
        $shop = mkShop(['slot_capacity' => 10]);
        $asapLate = mkPartnerOrder($shop, OrderStatus::Paid, ['paid_at' => now()->subMinutes(5)]);   // ready 10:25
        $slotEarly = mkPartnerOrder($shop, OrderStatus::Paid, ['pickup_at' => slotAt('10:15'), 'paid_at' => now()]);
        $slotLater = mkPartnerOrder($shop, OrderStatus::Preparing, ['pickup_at' => slotAt('10:45'), 'paid_at' => now()->subHour()]);
        $asapEarly = mkPartnerOrder($shop, OrderStatus::Paid, ['paid_at' => now()->subMinutes(20)]); // ready 10:10

        $response = $this->getJson('/api/v1/partner/orders?scope=active', bearer($shop->user))->assertOk();

        expect($response->json('data.*.id'))->toBe([$asapEarly->id, $slotEarly->id, $asapLate->id, $slotLater->id])
            ->and($response->json('data.1.pickup_at'))->toBe('2026-11-30T10:15:00+08:00')
            ->and($response->json('data.0.pickup_at'))->toBeNull()
            ->and($response->json('data.1.ready_at'))->toBe('2026-11-30T10:15:00+08:00');
    });

    it('shows pickup_at on the student lists and detail', function () {
        $shop = mkShop();
        $order = mkOrder(User::factory()->create(), OrderStatus::Paid, ['pickup_at' => slotAt('10:45')], mkFood($shop));
        $headers = bearer($order->user);

        $this->getJson('/api/v1/orders?scope=active', $headers)->assertJsonPath('data.0.pickup_at', '2026-11-30T10:45:00+08:00')->assertJsonPath('data.0.ready_at', '2026-11-30T10:45:00+08:00');
        $this->getJson("/api/v1/orders/{$order->id}", $headers)->assertJsonPath('data.pickup_at', '2026-11-30T10:45:00+08:00');
    });

    it('validates slot_capacity on PATCH /partner/store', function (mixed $value, bool $ok) {
        $shop = mkShop();
        $response = $this->patchJson('/api/v1/partner/store', ['slot_capacity' => $value], bearer($shop->user));

        $ok ? $response->assertOk()->assertJsonPath('data.slot_capacity', $value) : $response->assertUnprocessable()->assertJsonValidationErrors('slot_capacity');
        expect($shop->fresh()->slot_capacity)->toBe($ok ? $value : 10);
    })->with([[0, false], [51, false], ['x', false], [null, false], [1, true], [50, true]]);

    it('shows the default slot_capacity', function () {
        $shop = mkShop();
        $this->getJson('/api/v1/partner/store', bearer($shop->user))->assertJsonPath('data.slot_capacity', 10);
    });
});

it('seeds slotted demo orders and one full slot', function () {
    freezeAt('10:00:00');
    $this->seed(Database\Seeders\BrowseDemoSeeder::class);
    $this->seed(Database\Seeders\PickupSlotsDemoSeeder::class);
    $this->seed(Database\Seeders\PickupSlotsDemoSeeder::class); // idempotent

    $shop = App\Models\Merchant::where('name', 'Kopi Corner (demo)')->firstOrFail();
    expect(Order::count())->toBe(3 + $shop->slot_capacity)
        ->and(Order::whereNull('pickup_at')->count())->toBe(0)
        ->and(PickupSlots::isFull($shop, slotAt('11:30')))->toBeTrue();
});
