<?php

const REVIEWS = '/api/v1/partner/reviews';

beforeEach(function () {
    salesNow();
    $this->shop = mkShop();
    $this->food = mkFood($this->shop, ['name' => 'Nasi Lemak']);
    $this->headers = bearer($this->shop->user);
});

it('pages 20 per page in the paginator shape', function () {
    foreach (range(1, 25) as $i) {
        mkRating($this->food, 5, '2026-12-03 10:00:00');
    }

    $page1 = $this->getJson(REVIEWS, $this->headers)->assertOk()->assertJsonStructure(['data', 'meta', 'links'])
        ->assertJsonPath('meta.total', 25)->assertJsonPath('meta.per_page', 20);
    $page2 = $this->getJson(REVIEWS.'?page=2', $this->headers)->assertOk();

    expect($page1->json('data'))->toHaveCount(20)->and($page2->json('data'))->toHaveCount(5);
});

it('orders newest updated first, then higher id first', function () {
    $old = mkRating($this->food, 3, '2026-12-01 10:00:00');
    $tieA = mkRating($this->food, 4, '2026-12-03 10:00:00');
    $tieB = mkRating($this->food, 5, '2026-12-03 10:00:00');
    $new = mkRating($this->food, 2, '2026-12-03 11:00:00');

    $ids = array_column($this->getJson(REVIEWS, $this->headers)->assertOk()->json('data'), 'id');

    expect($ids)->toBe([$new->id, $tieB->id, $tieA->id, $old->id]);
});

it('shows the contract fields only: no email or phone, null comment, trashed food name, iso time', function () {
    $rating = mkRating($this->food, 4, '2026-12-03 12:40:00');
    $rating->user->update(['name' => 'Aina binti Rahman', 'phone' => '+60123456789']);
    $this->food->delete();

    $response = $this->getJson(REVIEWS, $this->headers)->assertOk();

    expect($response->json('data'))->toBe([[
        'id' => $rating->id, 'stars' => 4, 'comment' => null, 'reviewer' => 'Aina R.',
        'food_name' => 'Nasi Lemak', 'updated_at' => '2026-12-03T12:40:00+08:00',
    ]]);
    expect($response->getContent())->not->toContain($rating->user->email)->not->toContain('60123456789');
});

it('leaves out hidden ratings and other shops', function () {
    $mine = mkRating($this->food, 5);
    mkRating($this->food, 1, attrs: ['hidden_at' => now()]);
    mkRating(mkFood(mkShop()), 5);

    expect(array_column($this->getJson(REVIEWS, $this->headers)->assertOk()->json('data'), 'id'))->toBe([$mine->id]);
});
