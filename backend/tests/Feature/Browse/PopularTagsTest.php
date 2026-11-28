<?php

const POPULAR = '/api/v1/tags/popular';

it('returns slug, name and integer food_count', function () {
    $shop = mkShop();
    mkFood($shop, [], ['rice']);
    mkFood($shop, [], ['rice']);

    $this->getJson(POPULAR, browseHeaders())->assertOk()
        ->assertExactJson(['data' => [['slug' => 'rice', 'name' => 'rice', 'food_count' => 2]]]);
});

it('ranks by visible food count, ties by name, and limits to 10', function () {
    $shop = mkShop();
    // 12 tags with 1 food each, plus "top" with 3 foods.
    foreach (range(1, 3) as $_) {
        mkFood($shop, [], ['top']);
    }
    foreach (['l', 'k', 'j', 'i', 'h', 'g', 'f', 'e', 'd', 'c', 'b', 'a'] as $name) {
        mkFood($shop, [], ["tag-$name"]);
    }

    $names = $this->getJson(POPULAR, browseHeaders())->assertOk()->json('data.*.name');

    expect($names)->toHaveCount(10)
        ->and($names)->toBe(['top', 'tag-a', 'tag-b', 'tag-c', 'tag-d', 'tag-e', 'tag-f', 'tag-g', 'tag-h', 'tag-i']);
});

it('counts a food once even with several of its tags', function () {
    $shop = mkShop();
    mkFood($shop, [], ['rice', 'spicy']);

    $this->getJson(POPULAR, browseHeaders())
        ->assertJsonPath('data.*.food_count', [1, 1]);
});

it('excludes tags that only inactive foods or inactive merchants use', function () {
    $active = mkShop();
    $hidden = mkShop(['is_active' => false]);
    mkFood($active, [], ['rice']);
    mkFood($active, ['is_active' => false], ['ghost-food']);
    mkFood($hidden, [], ['ghost-shop', 'rice']);
    mkTag('unused');

    $data = $this->getJson(POPULAR, browseHeaders())->assertOk()->json('data');

    expect($data)->toBe([['slug' => 'rice', 'name' => 'rice', 'food_count' => 1]]); // hidden shop's rice not counted
});

it('returns an empty list when nothing is tagged', function () {
    $this->getJson(POPULAR, browseHeaders())->assertOk()->assertExactJson(['data' => []]);
});
