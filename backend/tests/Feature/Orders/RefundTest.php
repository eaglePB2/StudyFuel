<?php

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\AdminAuditLog;
use App\Models\Food;
use App\Models\Order;
use App\Models\Payment;
use App\Notifications\OrderRefunded;
use App\Payments\FakeGateway;
use App\Payments\PaymentGateway;
use App\Services\Admin\AccountRuleException;
use App\Services\Admin\Refunds;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Notifications\SendQueuedNotifications;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Facades\Queue;

beforeEach(function () {
    Notification::fake();
    FakeGateway::$failRefunds = false;
    $this->admin = mkAdmin();
    actingAsAdmin($this->admin);
    $this->refunds = app(Refunds::class);
});

afterEach(fn () => FakeGateway::$failRefunds = false);

it('refunds an order in each refundable status', function (OrderStatus $status) {
    $order = mkRefundable($status);

    $this->refunds->refund($order, 'Food was cold');

    $order->refresh();
    $payment = $order->payment;
    expect($order->status)->toBe(OrderStatus::Refunded)->and($order->refunded_at)->not->toBeNull()->and($order->refund_reason)->toBe('Food was cold')
        ->and($payment->status)->toBe(PaymentStatus::Refunded)->and($payment->refund_id)->toStartWith('FAKE-REF-')
        ->and($payment->refund_status)->toBe('COMPLETED')->and($payment->refunded_at)->not->toBeNull();
})->with(OrderStatus::chain());

it('refuses every status that was never paid, and refunded itself', function (OrderStatus $status) {
    $order = Order::factory()->status($status)->create();
    Payment::factory()->create(['order_id' => $order->id, 'status' => PaymentStatus::Created]);

    expect(fn () => $this->refunds->refund($order, 'Food was cold'))->toThrow(AccountRuleException::class, "This order can't be refunded");
    expect($order->fresh()->status)->toBe($status)->and(AdminAuditLog::count())->toBe(0);
    Notification::assertNothingSent();
})->with([OrderStatus::PendingPayment, OrderStatus::Failed, OrderStatus::Expired, OrderStatus::Cancelled, OrderStatus::Refunded]);

it('refuses a paid order whose payment has no capture id', function () {
    $order = mkRefundable();
    $order->payment->update(['capture_id' => null]);

    expect(fn () => $this->refunds->refund($order, 'Food was cold'))->toThrow(AccountRuleException::class, "This order can't be refunded");
});

it('cannot refund twice', function () {
    $order = mkRefundable();
    $gateway = app(PaymentGateway::class);

    $this->refunds->refund($order, 'Food was cold');
    expect(fn () => $this->refunds->refund($order, 'Food was cold'))->toThrow(AccountRuleException::class, "can't be refunded");

    expect($gateway->refundCalls)->toBe(1)->and(AdminAuditLog::where('action', 'order.refunded')->count())->toBe(1);
});

it('validates the reason length', function (string $reason) {
    $order = mkRefundable();

    expect(fn () => $this->refunds->refund($order, $reason))->toThrow(AccountRuleException::class, 'reason of 5 to 300');
    expect($order->fresh()->status)->toBe(OrderStatus::Paid);
})->with(['', 'abcd', '    ab   ']);

it('accepts a reason of exactly 300 characters and refuses 301', function () {
    $order = mkRefundable();

    expect(fn () => $this->refunds->refund($order, str_repeat('x', 301)))->toThrow(AccountRuleException::class);
    $this->refunds->refund($order, str_repeat('x', 300));

    expect($order->fresh()->refund_reason)->toHaveLength(300);
});

it('puts the stock back only when the order was still paid', function (OrderStatus $status, int $stock) {
    $order = mkRefundable($status);
    $food = Food::find(lineOf($order)->food_id);

    $this->refunds->refund($order, 'Food was cold');

    expect($food->fresh()->stock)->toBe($stock);
    expect(AdminAuditLog::where('action', 'order.refunded')->sole()->changes['restocked'])->toBe([null, $status === OrderStatus::Paid]);
})->with([
    'paid' => [OrderStatus::Paid, 12],
    'preparing' => [OrderStatus::Preparing, 10],
    'ready' => [OrderStatus::Ready, 10],
    'collected' => [OrderStatus::Collected, 10],
]);

it('restocks a food the partner has since removed', function () {
    $order = mkRefundable();
    $food = Food::find(lineOf($order)->food_id);
    $food->delete();

    $this->refunds->refund($order, 'Food was cold');

    expect(Food::withTrashed()->find($food->id)->stock)->toBe(12);
});

it('changes nothing when the gateway fails: no status, no stock, no audit entry, no mail', function () {
    $order = mkRefundable();
    $food = Food::find(lineOf($order)->food_id);
    FakeGateway::$failRefunds = true;

    expect(fn () => $this->refunds->refund($order, 'Food was cold'))
        ->toThrow(AccountRuleException::class, 'The payment provider could not refund this order. Nothing was changed. Try again later.');

    $order->refresh();
    expect($order->status)->toBe(OrderStatus::Paid)->and($order->refunded_at)->toBeNull()->and($order->refund_reason)->toBeNull()
        ->and($order->payment->status)->toBe(PaymentStatus::Captured)->and($order->payment->refund_id)->toBeNull()
        ->and($food->fresh()->stock)->toBe(10)->and(AdminAuditLog::count())->toBe(0);
    Notification::assertNothingSent();
});

it('fails by order code in local/testing only', function () {
    $order = mkRefundable();
    $order->update(['code' => 'SF-FAIL42']);

    expect(fn () => $this->refunds->refund($order, 'Food was cold'))->toThrow(AccountRuleException::class, 'The payment provider could not');

    $this->app['env'] = 'production';
    $this->refunds->refund($order, 'Food was cold');
    expect($order->fresh()->status)->toBe(OrderStatus::Refunded);
});

it('writes one audit entry with code, amount, previous status and restock', function () {
    $order = mkRefundable(OrderStatus::Preparing);

    $this->refunds->refund($order, 'Food was cold');

    $entry = AdminAuditLog::sole();
    expect($entry->action)->toBe('order.refunded')->and($entry->admin_id)->toBe($this->admin->id)->and($entry->subject_id)->toBe($order->id)
        ->and($entry->changes)->toEqual([
            'order_code' => [null, $order->code], 'amount_sen' => [null, 1000], 'previous_status' => [null, 'preparing'], 'restocked' => [null, false],
        ]);
});

it('mails the student, whatever state the account is in, with no admin identity', function () {
    $order = mkRefundable(OrderStatus::Collected);
    $order->user->forceFill(['deactivated_at' => now()])->save();

    $this->refunds->refund($order, 'Food was cold');

    Notification::assertSentTo($order->user, OrderRefunded::class, function (OrderRefunded $n) use ($order) {
        $mail = $n->toMail($order->user);
        $text = $mail->subject.' '.implode(' ', array_merge($mail->introLines, $mail->outroLines));

        expect($mail->subject)->toBe("Your StudyFuel order {$order->code} was refunded")
            ->and($text)->toContain('Kopi Corner')->toContain('RM 10.00')->toContain('Food was cold')
            ->toContain('Refunds usually reach your original payment method within a few days')->toContain('Contact the StudyFuel team if you have questions')
            ->not->toContain($this->admin->name)->not->toContain($this->admin->email);

        return true;
    });
});

it('queues the mail after commit', function () {
    Notification::swap(new Illuminate\Notifications\ChannelManager(app()));
    Queue::fake();
    $order = mkRefundable();

    expect(new OrderRefunded('SF-ABC234', 'Shop', 1000, 'Reason here'))->toBeInstanceOf(ShouldQueue::class)->afterCommit->toBeTrue();

    $this->refunds->refund($order, 'Food was cold');

    Queue::assertPushed(SendQueuedNotifications::class);
});

it('sends nothing and rolls back when the admin gives a bad reason', function () {
    $order = mkRefundable();

    try {
        $this->refunds->refund($order, 'no');
    } catch (AccountRuleException) {
    }

    Notification::assertNothingSent();
});
