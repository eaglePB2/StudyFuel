<?php

use App\Enums\OrderStatus;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\OrderItem;
use App\Models\User;

beforeEach(function () {
    freezeAt('10:00:00');
    $this->student = User::factory()->create();
    $this->headers = bearer($this->student);
    $this->food = mkFood(mkShop());
    $this->item = lineOf(mkOrder($this->student, OrderStatus::Collected, [], $this->food));
});

function rate(object $test, $item, array $body, ?array $headers = null)
{
    return $test->putJson("/api/v1/order-items/{$item->id}/rating", $body, $headers ?? $test->headers);
}

it('creates a rating and answers with it', function () {
    rate($this, $this->item, ['stars' => 4, 'comment' => 'Sambal was great'])->assertOk()
        ->assertExactJson(['data' => ['stars' => 4, 'comment' => 'Sambal was great', 'updated_at' => '2026-11-30T10:00:00+08:00']]);

    $row = FoodRating::firstOrFail();
    expect($row->user_id)->toBe($this->student->id)->and($row->food_id)->toBe($this->food->id);
});

it('takes user and food from the item, never the client', function () {
    rate($this, $this->item, ['stars' => 5, 'user_id' => 999, 'food_id' => 999])->assertOk();

    $row = FoodRating::firstOrFail();
    expect($row->user_id)->toBe($this->student->id)->and($row->food_id)->toBe($this->food->id);
});

it('hides another student\'s item, and unknown ids, as 404', function () {
    $other = lineOf(mkOrder(User::factory()->create(), OrderStatus::Collected));

    rate($this, $other, ['stars' => 5])->assertNotFound()->assertJsonPath('code', 'not_found');
    $this->putJson('/api/v1/order-items/999999/rating', ['stars' => 5], $this->headers)->assertNotFound();
    // 404 comes before validation: a bad body must not reveal that the item exists
    rate($this, $other, ['stars' => 0])->assertNotFound();
    expect(FoodRating::count())->toBe(0);
});

it('refuses to rate before the order is collected', function (OrderStatus $status) {
    $item = lineOf(mkOrder($this->student, $status));

    rate($this, $item, ['stars' => 5])->assertUnprocessable()->assertJsonPath('code', 'order_not_collected');
    expect(FoodRating::count())->toBe(0);
})->with([OrderStatus::Paid, OrderStatus::Preparing, OrderStatus::Ready, OrderStatus::PendingPayment]);

it('validates the fields', function (array $body, string $field) {
    rate($this, $this->item, $body)->assertUnprocessable()->assertJsonValidationErrors($field);
})->with([
    'zero' => [['stars' => 0], 'stars'],
    'six' => [['stars' => 6], 'stars'],
    'missing' => [[], 'stars'],
    'float string' => [['stars' => '4.5'], 'stars'],
    'float' => [['stars' => 4.5], 'stars'],
    'text' => [['stars' => 'abc'], 'stars'],
    'bool' => [['stars' => true], 'stars'],
    'array' => [['stars' => [4]], 'stars'],
    'long comment' => [['stars' => 4, 'comment' => str_repeat('a', 501)], 'comment'],
    'comment array' => [['stars' => 4, 'comment' => ['x']], 'comment'],
    'nul byte' => [['stars' => 4, 'comment' => "a\0b"], 'comment'],
]);

it('accepts a 500-char comment, counting characters not bytes', function () {
    rate($this, $this->item, ['stars' => 4, 'comment' => str_repeat('é', 500)])->assertOk();
});

it('trims the comment; empty becomes null', function (?string $sent, ?string $stored) {
    rate($this, $this->item, ['stars' => 4, 'comment' => $sent])->assertOk()->assertJsonPath('data.comment', $stored);
    expect(FoodRating::firstOrFail()->comment)->toBe($stored);
})->with([['  nice  ', 'nice'], ['', null], ['   ', null], [null, null]]);

it('stores markup untouched (plain text; clients escape on display)', function () {
    $html = '<b>hi</b>';
    rate($this, $this->item, ['stars' => 3, 'comment' => $html])->assertOk()->assertJsonPath('data.comment', $html);

    expect(FoodRating::firstOrFail()->comment)->toBe($html);
});

it('upserts: rating twice keeps one row', function () {
    rate($this, $this->item, ['stars' => 2, 'comment' => 'meh'])->assertOk();
    $this->travel(5)->minutes();
    rate($this, $this->item, ['stars' => 5])->assertOk()->assertJsonPath('data.comment', null);

    expect(FoodRating::count())->toBe(1)->and(FoodRating::first()->stars)->toBe(5);
});

it('recomputes the food average and count on every write', function () {
    rate($this, $this->item, ['stars' => 4])->assertOk();
    expect($this->food->fresh())->rating_average->toBe(4.0)->rating_count->toBe(1);

    $other = User::factory()->create();
    $otherItem = lineOf(mkOrder($other, OrderStatus::Collected, [], $this->food));
    rate($this, $otherItem, ['stars' => 1], bearer($other))->assertOk();
    expect($this->food->fresh())->rating_average->toBe(2.5)->rating_count->toBe(2);

    rate($this, $this->item, ['stars' => 2])->assertOk(); // an edit lowers the average
    expect($this->food->fresh())->rating_average->toBe(1.5)->rating_count->toBe(2);
});

it('rounds the average to 2 decimals', function () {
    foreach ([5, 5, 4] as $stars) {
        $user = User::factory()->create();
        rate($this, lineOf(mkOrder($user, OrderStatus::Collected, [], $this->food)), ['stars' => $stars], bearer($user))->assertOk();
    }

    expect($this->food->fresh())->rating_average->toBe(4.67)->rating_count->toBe(3);
});

it('leaves hidden ratings out of the average and count, and 0/0 when all are hidden', function () {
    $other = User::factory()->create();
    $otherItem = lineOf(mkOrder($other, OrderStatus::Collected, [], $this->food));
    rate($this, $otherItem, ['stars' => 1], bearer($other))->assertOk();
    FoodRating::where('order_item_id', $otherItem->id)->update(['hidden_at' => now()]);

    rate($this, $this->item, ['stars' => 5])->assertOk();
    expect($this->food->fresh())->rating_average->toBe(5.0)->rating_count->toBe(1);

    FoodRating::query()->update(['hidden_at' => now()]);
    rate($this, $this->item, ['stars' => 3])->assertOk(); // the hidden row stays hidden when its owner edits
    expect($this->food->fresh())->rating_average->toBe(0.0)->rating_count->toBe(0);
});

it('keeps two lines of different foods apart', function () {
    $other = mkFood(mkShop());
    $order = mkOrder($this->student, OrderStatus::Collected, [], $this->food);
    $second = OrderItem::factory()->create(['order_id' => $order->id, 'food_id' => $other->id]);

    rate($this, lineOf($order), ['stars' => 5])->assertOk();
    rate($this, $second, ['stars' => 2])->assertOk();

    expect($this->food->fresh())->rating_average->toBe(5.0)->rating_count->toBe(1)
        ->and(Food::find($other->id))->rating_average->toBe(2.0)->rating_count->toBe(1);
});
