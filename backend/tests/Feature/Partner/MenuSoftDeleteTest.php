<?php

use App\Enums\OrderStatus;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\User;

/** Soft-deleted foods must vanish from Browse and checkout but keep old orders and ratings working. */
beforeEach(function () {
    freezeAt('10:00:00');
    $this->shop = mkOpenShop();
    $this->food = mkFood($this->shop, ['name' => 'Nasi Lemak', 'price_sen' => 850, 'stock' => 5], ['rice']);
    $this->student = browseHeaders();
});

it('captures an order whose food was deleted while it waited for payment', function () {
    $headers = bearer(User::factory()->create());
    $id = $this->postJson('/api/v1/orders', cartBody($this->shop, [[$this->food, 2]]), $headers)->assertCreated()->json('data.id');
    $this->food->delete();
    approveFakePayment($id);

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertOk()->assertJsonPath('data.status', 'paid');
    expect(Food::withTrashed()->find($this->food->id)->stock)->toBe(3);
});

it('fails capture with out_of_stock for a deleted food with too little stock', function () {
    $headers = bearer(User::factory()->create());
    $id = $this->postJson('/api/v1/orders', cartBody($this->shop, [[$this->food, 5]]), $headers)->assertCreated()->json('data.id');
    $this->food->delete();
    $this->food->forceFill(['stock' => 1])->saveQuietly();
    approveFakePayment($id);

    $this->postJson("/api/v1/orders/{$id}/capture", [], $headers)->assertUnprocessable()->assertJsonPath('code', 'out_of_stock');
});

it('refuses to quote or order a deleted food', function () {
    $this->food->delete();
    $headers = bearer(User::factory()->create());

    $this->postJson('/api/v1/checkout/quote', cartBody($this->shop, [[$this->food, 1]]), $headers)
        ->assertOk()->assertJsonPath('data.lines.0.problem', 'unavailable')->assertJsonPath('data.can_order', false);
    $this->postJson('/api/v1/orders', cartBody($this->shop, [[$this->food, 1]]), $headers)->assertStatus(422);
});

it('rates a collected line of a deleted food and recomputes the trashed food', function () {
    $student = User::factory()->create();
    $item = lineOf(mkOrder($student, OrderStatus::Collected, [], $this->food));
    $this->food->delete();

    $this->putJson("/api/v1/order-items/{$item->id}/rating", ['stars' => 4, 'comment' => 'Good'], bearer($student))->assertOk();
    $this->putJson("/api/v1/order-items/{$item->id}/rating", ['stars' => 2], bearer($student))->assertOk();

    $food = Food::withTrashed()->find($this->food->id);
    expect($food->rating_count)->toBe(1)->and($food->rating_average)->toBe(2.0)
        ->and(FoodRating::count())->toBe(1);
});

it('keeps old orders readable after the food is deleted', function () {
    $student = User::factory()->create();
    $order = mkOrder($student, OrderStatus::Paid, [], $this->food);
    $this->food->delete();

    $this->getJson("/api/v1/orders/{$order->id}", bearer($student))->assertOk()->assertJsonPath('data.items.0.food_id', $this->food->id);
    expect(lineOf($order)->food->id)->toBe($this->food->id); // OrderItem::food() sees the trashed row
});

it('hides a deleted food from every Browse surface', function () {
    $other = mkFood($this->shop, ['name' => 'Nasi Goreng'], ['soup']);
    FoodRating::factory()->forItem(lineOf(mkOrder(User::factory()->create(), OrderStatus::Collected, [], $this->food)))->create(['comment' => 'nice']);
    $this->food->delete();

    $names = fn (string $uri) => array_column($this->getJson($uri, $this->student)->assertOk()->json('data'), 'name');
    expect($names('/api/v1/foods'))->toBe([$other->name])
        ->and($names('/api/v1/foods?q=lemak'))->toBe([])
        ->and($names('/api/v1/tags/popular'))->toBe(['soup'])
        ->and($this->getJson('/api/v1/merchants/'.$this->shop->id, $this->student)->assertOk()->json('data.tags'))->toBe(['soup']);
    $this->getJson('/api/v1/foods/'.$this->food->id, $this->student)->assertNotFound();
    $this->getJson('/api/v1/foods/'.$this->food->id.'/reviews', $this->student)->assertNotFound();
    $this->getJson('/api/v1/merchants', $this->student)->assertOk()->assertJsonPath('data.0.tags', ['soup']);
});
