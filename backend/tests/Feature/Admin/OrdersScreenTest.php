<?php

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Filament\Resources\AuditLogs\Pages\ListAdminAuditLogs;
use App\Filament\Resources\Orders\Pages\ListOrders;
use App\Filament\Resources\Orders\Pages\ViewOrder;
use App\Filament\Resources\Shops\ShopResource;
use App\Filament\Resources\Students\StudentResource;
use App\Models\AdminAuditLog;
use App\Models\Food;
use App\Models\Order;
use App\Models\Payment;
use App\Models\User;
use App\Notifications\OrderRefunded;
use App\Payments\FakeGateway;
use Filament\Actions\Testing\TestAction;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Notification;
use Livewire\Livewire;

beforeEach(function () {
    Notification::fake();
    FakeGateway::$failRefunds = FakeGateway::$alreadyRefunded = false;
    $this->admin = mkAdmin();
    actingAsAdmin($this->admin);
});

afterEach(fn () => FakeGateway::$failRefunds = FakeGateway::$alreadyRefunded = false);

it('hides never-paid orders by default and shows them when asked', function () {
    $old = mkRefundable(OrderStatus::Collected);
    $refunded = mkRefundable(OrderStatus::Refunded);
    $pending = Order::factory()->create();

    Livewire::test(ListOrders::class)
        ->assertCanSeeTableRecords([$old, $refunded])->assertCanNotSeeTableRecords([$pending])
        ->filterTable('status', ['pending_payment'])->assertCanSeeTableRecords([$pending])->assertCanNotSeeTableRecords([$old, $refunded]);
});

it('searches by code, student name, student email and shop name', function () {
    $a = mkOrder(User::factory()->create(['name' => 'Aina Rahman', 'email' => 'aina@student.example.edu']), OrderStatus::Paid, [], mkFood(mkShop(['name' => 'Kopi Corner'])));
    $b = mkOrder(User::factory()->create(['name' => 'Budi Santoso', 'email' => 'budi@student.example.edu']), OrderStatus::Paid, [], mkFood(mkShop(['name' => 'Nasi House'])));

    foreach ([[$a->code, $a, $b], [strtolower($a->code), $a, $b], ['Aina', $a, $b], ['budi@student', $b, $a], ['Nasi House', $b, $a]] as [$term, $found, $other]) {
        Livewire::test(ListOrders::class)->searchTable($term)->assertCanSeeTableRecords([$found])->assertCanNotSeeTableRecords([$other]);
    }
});

it('names the Filter button after its badge count (axe label-content-name-mismatch)', function () {
    Livewire::test(ListOrders::class)->assertSeeHtml('aria-label="1 active filters"')
        ->removeTableFilter('status')->assertSeeHtml('aria-label="Filter"');
});

it('filters by status', function () {
    $shop = mkShop();
    $collected = mkSale($shop, '2026-12-04 00:30:00');
    $ready = mkSale($shop, '2026-12-04 01:00:00', status: OrderStatus::Ready);

    Livewire::test(ListOrders::class)->filterTable('status', ['ready'])->assertCanSeeTableRecords([$ready])->assertCanNotSeeTableRecords([$collected]);
});

it('filters by shop', function () {
    [$mine, $other] = [mkSale($shop = mkShop(), '2026-12-04 00:30:00'), mkSale(mkShop(), '2026-12-04 00:30:00')];

    Livewire::test(ListOrders::class)->filterTable('shop', $shop->id)->assertCanSeeTableRecords([$mine])->assertCanNotSeeTableRecords([$other]);
});

it('filters by a paid-at range in campus time', function () {
    $shop = mkShop();
    $late = mkSale($shop, '2026-12-03 23:30:00'); // 23:30 campus time on the 3rd
    $early = mkSale($shop, '2026-12-04 00:30:00');

    Livewire::test(ListOrders::class)
        ->filterTable('paid_at', ['paid_from' => '2026-12-04', 'paid_until' => null])->assertCanSeeTableRecords([$early])->assertCanNotSeeTableRecords([$late]);
    Livewire::test(ListOrders::class)
        ->filterTable('paid_at', ['paid_until' => '2026-12-03'])->assertCanSeeTableRecords([$late])->assertCanNotSeeTableRecords([$early]);
});

it('sorts newest first', function () {
    $first = mkRefundable();
    $second = mkRefundable();
    $second->forceFill(['created_at' => now()->addMinutes(5)])->save();

    Livewire::test(ListOrders::class)->assertCanSeeTableRecords([$second, $first], inOrder: true);
});

it('links the student and the shop, shows words for empty cells and no dashes', function () {
    $order = mkRefundable();
    $order->forceFill(['paid_at' => null])->save();

    Livewire::test(ListOrders::class)->filterTable('status', ['paid'])
        ->assertSee(StudentResource::getUrl('view', ['record' => $order->user_id]))
        ->assertSee(htmlspecialchars(ShopResource::getUrl('index', ['tableSearch' => $order->merchant->name]), ENT_QUOTES))
        ->assertSee('Not paid')->assertSee('RM 10.00')->assertDontSee('—');
});

it('loads the page in the same number of queries for 2 orders and for 12', function () {
    $count = function (): int {
        DB::flushQueryLog();
        DB::enableQueryLog();
        Livewire::test(ListOrders::class)->assertSuccessful();

        return count(DB::getQueryLog());
    };
    foreach (range(1, 2) as $_) {
        mkRefundable();
    }
    $few = $count();
    foreach (range(1, 10) as $_) {
        mkRefundable();
    }

    expect($count())->toBe($few);
});

it('shows the order on its view page: items, totals, campus times, no placeholders', function () {
    $order = mkRefundable(OrderStatus::Preparing);
    $order->forceFill(['paid_at' => '2026-12-03 02:00:00', 'preparing_at' => '2026-12-03 02:05:00'])->save();

    Livewire::test(ViewOrder::class, ['record' => $order->id])
        ->assertSee($order->code)->assertSee('Aina Rahman')->assertSee('Kopi Corner')->assertSee('RM 5.00')->assertSee('RM 10.00')
        ->assertSee('3 Dec 2026 10:00')->assertSee('3 Dec 2026 10:05')->assertSee('FAKE-CAP-1')->assertSee('Demo')
        ->assertDontSee('Collected')->assertDontSee('Refund id')->assertDontSee('—');
});

it('offers Refund only on a refundable order, with the stock sentence and the amount on the button', function (OrderStatus $status, string $sentence) {
    $order = mkRefundable($status);

    $page = Livewire::test(ViewOrder::class, ['record' => $order->id])->assertActionVisible('refund')->mountAction('refund');
    $action = $page->instance()->getMountedAction();

    expect($action->getModalDescription())->toContain($sentence)->toContain('Aina Rahman')->toContain('RM 10.00')
        ->and($action->getModalSubmitActionLabel())->toBe('Refund RM 10.00');
})->with([
    'paid' => [OrderStatus::Paid, "Stock will be put back: the stall hasn't started this order"],
    'preparing' => [OrderStatus::Preparing, 'Stock stays as is: the stall has already prepared this order'],
    'collected' => [OrderStatus::Collected, 'Stock stays as is: the stall has already prepared this order'],
]);

it('hides Refund on orders that cannot be refunded', function (OrderStatus $status) {
    $order = Order::factory()->status($status)->create();
    Payment::factory()->create(['order_id' => $order->id, 'status' => PaymentStatus::Created]);

    Livewire::test(ViewOrder::class, ['record' => $order->id])->assertActionHidden('refund');
})->with([OrderStatus::PendingPayment, OrderStatus::Failed, OrderStatus::Expired, OrderStatus::Cancelled, OrderStatus::Refunded]);

it('explains why a paid order with no payment capture cannot be refunded', function () {
    $message = "This order can't be refunded here: no payment capture was recorded. Refund it in the payment provider's dashboard.";
    $order = Order::factory()->status(OrderStatus::Paid)->create();
    $payment = Payment::factory()->create(['order_id' => $order->id, 'status' => PaymentStatus::Captured, 'capture_id' => null]);

    Livewire::test(ViewOrder::class, ['record' => $order->id])->assertActionHidden('refund')->assertSeeText($message);

    $payment->update(['capture_id' => 'FAKE-CAP-1']);
    Livewire::test(ViewOrder::class, ['record' => $order->id])->assertActionVisible('refund')->assertDontSeeText($message);
});

it('refunds from the view page, shows the refund block, audits and mails', function () {
    $order = mkRefundable(OrderStatus::Paid);
    $food = Food::find(lineOf($order)->food_id);

    Livewire::test(ViewOrder::class, ['record' => $order->id])
        ->callAction('refund', ['reason' => 'Food was cold'])->assertNotified('Order refunded')->assertHasNoActionErrors()
        ->assertActionHidden('refund')->assertSee('Food was cold')->assertSee('DEMO-REF-')->assertSee('COMPLETED');

    expect($order->fresh()->status)->toBe(OrderStatus::Refunded)->and($food->fresh()->stock)->toBe(12)
        ->and(AdminAuditLog::where('action', 'order.refunded')->sole()->admin_id)->toBe($this->admin->id);
    Notification::assertSentTo($order->user, OrderRefunded::class);
    Livewire::test(ListAdminAuditLogs::class)->assertSee($order->code);
});

it('requires a reason of 5 to 300 characters in the form', function (string $reason) {
    $order = mkRefundable();

    Livewire::test(ViewOrder::class, ['record' => $order->id])->callAction('refund', ['reason' => $reason])->assertHasActionErrors(['reason']);

    expect($order->fresh()->status)->toBe(OrderStatus::Paid);
})->with(['', 'abcd']);

it('shows a red notification and changes nothing when PayPal fails', function () {
    $order = mkRefundable();
    FakeGateway::$failRefunds = true;

    Livewire::test(ViewOrder::class, ['record' => $order->id])->callAction('refund', ['reason' => 'Food was cold'])
        ->assertNotified('The payment provider could not refund this order. Nothing was changed. Try again later.');

    expect($order->fresh()->status)->toBe(OrderStatus::Paid)->and(AdminAuditLog::count())->toBe(0);
    Notification::assertNothingSent();
});

it('records an order the provider already refunded by hand as refunded, with no refund id, and says so', function () {
    $order = mkRefundable(OrderStatus::Paid);
    $food = Food::find(lineOf($order)->food_id);
    FakeGateway::$alreadyRefunded = true;

    Livewire::test(ViewOrder::class, ['record' => $order->id])
        ->callAction('refund', ['reason' => 'Food was cold'])
        ->assertNotified('Order marked refunded: the payment provider had already refunded this payment');

    $payment = $order->payment->fresh();
    expect($order->fresh()->status)->toBe(OrderStatus::Refunded)
        ->and($payment->status)->toBe(PaymentStatus::Refunded)->and($payment->refund_id)->toBeNull()->and($payment->refunded_at)->not->toBeNull()
        ->and($food->fresh()->stock)->toBe(12)
        ->and(AdminAuditLog::where('action', 'order.refunded')->sole()->changes['already_refunded_at_provider'])->toBe([null, true]);
    Notification::assertSentTo($order->user, OrderRefunded::class);
});

it('exports the filtered orders as CSV with the spec columns, escaped, and audits it', function () {
    $order = mkOrder(User::factory()->create(['name' => 'Aina Rahman', 'email' => 'aina@student.example.edu']), OrderStatus::Refunded, [
        'total_sen' => 1250, 'created_at' => '2026-12-03 01:00:00', 'paid_at' => '2026-12-03 01:05:00', 'refunded_at' => '2026-12-03 03:00:00', 'refund_reason' => '=cmd, "bad"',
    ], mkFood(mkShop(['name' => '=Evil Shop'])));
    mkRefundable(OrderStatus::Collected);

    $expected = "\xEF\xBB\xBF".'Code,Created,"Paid at","Pickup at",Status,Shop,"Student name","Student email","Total (RM)","Refunded at","Refund reason"'."\n"
        .$order->code.',"2026-12-03 09:00","2026-12-03 09:05",,refunded,"\'=Evil Shop","Aina Rahman",aina@student.example.edu,12.50,"2026-12-03 11:00","\'=cmd, ""bad"""'."\n";

    Livewire::test(ListOrders::class)->searchTable($order->code)
        ->callAction(TestAction::make('export')->table())->assertFileDownloaded('orders.csv', $expected);

    expect(AdminAuditLog::where('action', 'export.orders')->sole()->changes)->toBe(['rows' => [null, 1]]);
});

it('shows the pickup slot in the table and on the detail page, ASAP when none', function () {
    $slotted = mkRefundable();
    $slotted->forceFill(['pickup_at' => '2026-12-03 04:30:00'])->save(); // 12:30 campus time
    $asap = mkRefundable();

    Livewire::test(ListOrders::class)->assertSee('03 Dec 12:30')->assertSee('ASAP');
    Livewire::test(ViewOrder::class, ['record' => $slotted->id])->assertSee('Pickup')->assertSee('03 Dec 12:30')->assertDontSee('ASAP');
    Livewire::test(ViewOrder::class, ['record' => $asap->id])->assertSee('Pickup')->assertSee('ASAP');
});

it('sorts by pickup time, ASAP last when ascending', function () {
    $late = mkRefundable();
    $late->forceFill(['pickup_at' => '2026-12-03 06:00:00'])->save();
    $early = mkRefundable();
    $early->forceFill(['pickup_at' => '2026-12-03 04:00:00'])->save();
    $asap = mkRefundable();

    Livewire::test(ListOrders::class)->sortTable('pickup_at')->assertCanSeeTableRecords([$early, $late, $asap], inOrder: true);
});

it('exports Pickup at after Paid at: local time for a slot, empty for ASAP', function () {
    $row = fn (array $attrs, string $pickup) => function () use ($attrs, $pickup) {
        $order = mkOrder(User::factory()->create(['name' => 'Aina Rahman', 'email' => 'aina@student.example.edu']), OrderStatus::Paid, ['total_sen' => 1250, 'created_at' => '2026-12-03 01:00:00', 'paid_at' => '2026-12-03 01:05:00', ...$attrs], mkFood(mkShop(['name' => 'Kopi'])));

        Livewire::test(ListOrders::class)->searchTable($order->code)->callAction(TestAction::make('export')->table())
            ->assertFileDownloaded('orders.csv', "\xEF\xBB\xBF".'Code,Created,"Paid at","Pickup at",Status,Shop,"Student name","Student email","Total (RM)","Refunded at","Refund reason"'."\n"
                .$order->code.',"2026-12-03 09:00","2026-12-03 09:05",'.$pickup.',paid,Kopi,"Aina Rahman",aina@student.example.edu,12.50,,'."\n");
    };

    $row(['pickup_at' => '2026-12-03 04:30:00'], '"2026-12-03 12:30"')();
    User::where('email', 'aina@student.example.edu')->update(['email' => 'old@student.example.edu']);
    $row([], '')();
});
