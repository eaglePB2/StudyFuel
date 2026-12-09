<?php

use App\Models\Food;
use App\Models\Merchant;
use App\Models\Tag;
use Illuminate\Support\Facades\DB;
use Illuminate\Testing\TestResponse;

/** A valid create body; override any field. */
function foodBody(array $override = []): array
{
    return array_merge(['name' => 'Nasi Lemak Ayam', 'price_sen' => 850, 'stock' => 12], $override);
}

beforeEach(function () {
    $this->shop = mkShop();
    $this->headers = bearer($this->shop->user);
});

function menuNames(object $test, string $query = ''): array
{
    return array_column($test->getJson(MENU.$query, $test->headers)->assertOk()->json('data'), 'name');
}

function createFood(object $test, array $body): TestResponse
{
    return $test->postJson(MENU, $body, $test->headers);
}

it('creates a food with the defaults: on the menu, no tags, shop from the token', function () {
    $this->freezeTime();
    $res = createFood($this, foodBody(['description' => 'Coconut rice', 'merchant_id' => 999]))->assertCreated();

    $res->assertExactJson(['data' => [
        'id' => $res->json('data.id'), 'name' => 'Nasi Lemak Ayam', 'description' => 'Coconut rice',
        'price_sen' => 850, 'stock' => 12, 'is_active' => true, 'admin_hidden' => null, 'low_stock' => false, 'image_url' => null,
        'tags' => [], 'rating_average' => 0, 'rating_count' => 0,
        'updated_at' => now()->setTimezone('Asia/Kuala_Lumpur')->toIso8601String(),
    ]]);
    expect(Food::find($res->json('data.id'))->merchant_id)->toBe($this->shop->id);
});

it('trims the name and turns an empty description into null', function () {
    createFood($this, foodBody(['name' => '  Teh Tarik  ', 'description' => '']))
        ->assertCreated()->assertJsonPath('data.name', 'Teh Tarik')->assertJsonPath('data.description', null);
});

it('checks the name length 2-80', function (string $name, bool $ok) {
    $res = createFood($this, foodBody(['name' => $name]));
    $ok ? $res->assertCreated() : $res->assertUnprocessable()->assertJsonValidationErrors('name');
})->with([
    '1' => [str_repeat('a', 1), false],
    '2' => [str_repeat('a', 2), true],
    '80' => [str_repeat('a', 80), true],
    '81' => [str_repeat('a', 81), false],
    'blank' => ['   ', false],
]);

it('requires name, price and stock', function () {
    createFood($this, [])->assertUnprocessable()->assertJsonValidationErrors(['name', 'price_sen', 'stock']);
});

it('keeps names unique per shop, case-insensitively, among non-deleted foods', function () {
    $food = mkFood($this->shop, ['name' => 'Nasi Lemak']);

    createFood($this, foodBody(['name' => 'nasi LEMAK']))->assertUnprocessable()->assertJsonValidationErrors('name');
    createFood($this, foodBody(['name' => ' Nasi Lemak ']))->assertUnprocessable()->assertJsonValidationErrors('name');

    mkFood(mkShop(), ['name' => 'Roti Canai']);
    createFood($this, foodBody(['name' => 'Roti Canai']))->assertCreated(); // another shop's name is free

    $food->delete();
    createFood($this, foodBody(['name' => 'Nasi Lemak']))->assertCreated(); // a deleted food's name is reusable
});

it('lets a PATCH keep its own name but not take a sibling\'s', function () {
    $food = mkFood($this->shop, ['name' => 'Nasi Lemak']);
    mkFood($this->shop, ['name' => 'Teh Tarik']);

    $this->patchJson(MENU.'/'.$food->id, ['name' => 'nasi lemak', 'stock' => 3], $this->headers)->assertOk()->assertJsonPath('data.name', 'nasi lemak');
    $this->patchJson(MENU.'/'.$food->id, ['name' => 'TEH tarik'], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('name');
});

it('checks the description length 500', function (int $len, bool $ok) {
    $res = createFood($this, foodBody(['description' => str_repeat('d', $len)]));
    $ok ? $res->assertCreated() : $res->assertUnprocessable()->assertJsonValidationErrors('description');
})->with([[500, true], [501, false]]);

it('checks price_sen is a strict integer 10-100000', function (mixed $price, bool $ok) {
    $res = createFood($this, foodBody(['price_sen' => $price]));
    $ok ? $res->assertCreated() : $res->assertUnprocessable()->assertJsonValidationErrors('price_sen');
})->with([[9, false], [10, true], [100000, true], [100001, false], ['850', false], [8.5, false], [null, false], [true, false]]);

it('checks stock is a strict integer 0-9999', function (mixed $stock, bool $ok) {
    $res = createFood($this, foodBody(['stock' => $stock]));
    $ok ? $res->assertCreated() : $res->assertUnprocessable()->assertJsonValidationErrors('stock');
})->with([[-1, false], [0, true], [9999, true], [10000, false], ['5', false], [1.5, false]]);

it('checks is_active is a real boolean', function (mixed $value, bool $ok) {
    $res = createFood($this, foodBody(['is_active' => $value]));
    $ok ? $res->assertCreated() : $res->assertUnprocessable()->assertJsonValidationErrors('is_active');
})->with([[false, true], [true, true], ['yes', false], [1, false], ['0', false], ['false', false]]);

it('saves a draft with is_active false', function () {
    createFood($this, foodBody(['is_active' => false]))->assertCreated()->assertJsonPath('data.is_active', false);
});

it('patches any subset and leaves the rest alone, tags included', function () {
    $food = mkFood($this->shop, ['name' => 'Nasi Lemak', 'price_sen' => 850, 'stock' => 12, 'description' => 'keep'], ['rice', 'spicy']);

    $this->patchJson(MENU.'/'.$food->id, ['is_active' => false], $this->headers)->assertOk()
        ->assertJsonPath('data.is_active', false)->assertJsonPath('data.stock', 12)->assertJsonPath('data.tags', ['rice', 'spicy']);
    $this->patchJson(MENU.'/'.$food->id, ['stock' => 20], $this->headers)->assertOk()->assertJsonPath('data.stock', 20);
    $this->patchJson(MENU.'/'.$food->id, ['description' => null], $this->headers)->assertOk()->assertJsonPath('data.description', null);
    $this->patchJson(MENU.'/'.$food->id, [], $this->headers)->assertOk();

    expect($food->fresh()->only('name', 'price_sen', 'stock', 'is_active'))->toBe(['name' => 'Nasi Lemak', 'price_sen' => 850, 'stock' => 20, 'is_active' => false]);
});

it('applies the same rules on PATCH', function () {
    $food = mkFood($this->shop);

    $this->patchJson(MENU.'/'.$food->id, ['price_sen' => 9, 'stock' => -1, 'name' => 'x'], $this->headers)
        ->assertUnprocessable()->assertJsonValidationErrors(['price_sen', 'stock', 'name']);
});

it('ignores merchant_id on PATCH', function () {
    $food = mkFood($this->shop);
    $this->patchJson(MENU.'/'.$food->id, ['merchant_id' => mkShop()->id, 'stock' => 4], $this->headers)->assertOk();

    expect($food->fresh()->merchant_id)->toBe($this->shop->id);
});

it('shows a food with its tags ordered by name', function () {
    $food = mkFood($this->shop, ['rating_average' => 4.25, 'rating_count' => 8], ['spicy', 'rice']);

    $this->getJson(MENU.'/'.$food->id, $this->headers)->assertOk()
        ->assertJsonPath('data.tags', ['rice', 'spicy'])->assertJsonPath('data.rating_average', 4.25)->assertJsonPath('data.rating_count', 8);
});

it('deletes softly and then 404s', function () {
    $food = mkFood($this->shop, [], ['rice']);

    $this->deleteJson(MENU.'/'.$food->id, [], $this->headers)->assertNoContent();
    $this->getJson(MENU.'/'.$food->id, $this->headers)->assertNotFound();
    expect(Food::withTrashed()->find($food->id))->not->toBeNull()
        ->and(Food::withTrashed()->find($food->id)->tags)->toHaveCount(1); // nothing detached
});

describe('tags', function () {
    it('normalises, reuses by slug, dedupes and orders', function () {
        $existing = mkTag('spicy');

        $res = createFood($this, foodBody(['tags' => ['rice', 'Spicy ', '  SPICY', 'Hot   Pot']]))->assertCreated();

        $res->assertJsonPath('data.tags', ['hot pot', 'rice', 'spicy']);
        expect(Tag::where('slug', 'spicy')->count())->toBe(1)
            ->and(Tag::where('slug', 'spicy')->first()->id)->toBe($existing->id)
            ->and(Tag::where('slug', 'hot-pot')->first()->name)->toBe('hot pot');
    });

    it('fails on the original index of a bad tag', function (array $tags, string $key) {
        createFood($this, foodBody(['tags' => $tags]))->assertUnprocessable()->assertJsonValidationErrors($key);
    })->with([
        'symbol' => [['rice', 'c++', 'ok'], 'tags.1'],
        'hyphen' => [['rice', 'hot-pot'], 'tags.1'],
        'accent' => [['café'], 'tags.0'],
        'one char' => [['rice', 'a'], 'tags.1'],
        'blank' => [['rice', '  '], 'tags.1'],
        'number' => [['rice', 5], 'tags.1'],
        'array item' => [['rice', ['x']], 'tags.1'],
        'too long' => [[str_repeat('a', 25)], 'tags.0'],
        'six' => [['aa', 'bb', 'cc', 'dd', 'ee', 'ff'], 'tags'],
    ]);

    it('checks the tag length 2-24 after normalising', function (string $tag, bool $ok) {
        $res = createFood($this, foodBody(['tags' => [$tag]]));
        $ok ? $res->assertCreated() : $res->assertUnprocessable()->assertJsonValidationErrors('tags.0');
    })->with([['a', false], ['ab', true], [str_repeat('a', 24), true], [str_repeat('a', 25), false], ['  '.str_repeat('a', 24).'  ', true]]);

    it('accepts 5 tags and 5 that collapse to fewer', function () {
        createFood($this, foodBody(['tags' => ['aa', 'bb', 'cc', 'dd', 'ee']]))->assertCreated()->assertJsonCount(5, 'data.tags');
        createFood($this, foodBody(['name' => 'Other', 'tags' => ['aa', 'AA', 'aa ']]))->assertCreated()->assertJsonCount(1, 'data.tags');
    });

    it('replaces tags on PATCH, clears with [] and leaves them when absent', function () {
        $food = mkFood($this->shop, [], ['rice', 'spicy']);

        $this->patchJson(MENU.'/'.$food->id, ['tags' => ['Soup']], $this->headers)->assertOk()->assertJsonPath('data.tags', ['soup']);
        $this->patchJson(MENU.'/'.$food->id, ['stock' => 1], $this->headers)->assertOk()->assertJsonPath('data.tags', ['soup']);
        $this->patchJson(MENU.'/'.$food->id, ['tags' => []], $this->headers)->assertOk()->assertJsonPath('data.tags', []);
        expect($food->fresh()->tags)->toHaveCount(0);
    });

    it('creates nothing when the food fails validation', function () {
        createFood($this, foodBody(['name' => 'x', 'tags' => ['brandnew']]))->assertUnprocessable();

        expect(Tag::where('slug', 'brandnew')->exists())->toBeFalse();
    });
});

describe('list', function () {
    beforeEach(function () {
        mkFood($this->shop, ['name' => 'banana', 'stock' => 5, 'is_active' => true]);   // low (boundary)
        mkFood($this->shop, ['name' => 'Apple', 'stock' => 6, 'is_active' => true]);    // not low
        mkFood($this->shop, ['name' => 'cherry', 'stock' => 0, 'is_active' => false]);  // low, off, sold out
        mkFood($this->shop, ['name' => 'Date_100%', 'stock' => 50, 'is_active' => false]);
        mkFood($this->shop, ['name' => 'gone', 'stock' => 0])->delete();
        mkFood(mkShop(), ['name' => 'Elsewhere', 'stock' => 0]);
    });

    it('lists own non-deleted foods ordered by lower(name), with counts and the threshold', function () {
        $this->getJson(MENU, $this->headers)->assertOk()
            ->assertJsonPath('meta', ['counts' => ['all' => 4, 'on' => 2, 'off' => 2, 'low_stock' => 2], 'low_stock_threshold' => 5])
            ->assertJsonPath('data.0.name', 'Apple');
        expect(menuNames($this, '?filter=all'))->toBe(['Apple', 'banana', 'cherry', 'Date_100%']);
    });

    it('filters', function () {
        expect(menuNames($this, '?filter=on'))->toBe(['Apple', 'banana'])
            ->and(menuNames($this, '?filter=off'))->toBe(['cherry', 'Date_100%'])
            ->and(menuNames($this, '?filter=low_stock'))->toBe(['banana', 'cherry']); // 5 yes, 6 no, 0 yes, off included
    });

    it('rejects an unknown filter', function () {
        $this->getJson(MENU.'?filter=nope', $this->headers)->assertUnprocessable()->assertJsonValidationErrors('filter');
    });

    it('searches by case-insensitive substring and escapes LIKE wildcards', function () {
        expect(menuNames($this, '?q=AN'))->toBe(['banana'])
            ->and(menuNames($this, '?q=%25'))->toBe(['Date_100%'])
            ->and(menuNames($this, '?q=_'))->toBe(['Date_100%'])
            ->and(menuNames($this, '?q=e_1'))->toBe(['Date_100%'])
            ->and(menuNames($this, '?q=zzz'))->toBe([]);
    });

    it('keeps the counts whatever q and filter say', function () {
        $this->getJson(MENU.'?q=zzz&filter=off', $this->headers)->assertJsonPath('meta.counts', ['all' => 4, 'on' => 2, 'off' => 2, 'low_stock' => 2]);
    });

    it('counts low stock with a custom threshold', function () {
        config(['studyfuel.low_stock_threshold' => 0]);

        $this->getJson(MENU, $this->headers)->assertJsonPath('meta.counts.low_stock', 1)->assertJsonPath('meta.low_stock_threshold', 0);
        expect(menuNames($this, '?filter=low_stock'))->toBe(['cherry']);
    });

    it('flags low_stock per food and loads tags without N+1', function () {
        // Frozen before any request: Sanctum writes last_used_at only when the second changes, so a request
        // that crossed a second boundary cost one extra query and the counts flaked.
        $this->freezeSecond();
        $rows = collect($this->getJson(MENU, $this->headers)->json('data'))->pluck('low_stock', 'name')->all();
        expect($rows)->toBe(['Apple' => false, 'banana' => true, 'cherry' => true, 'Date_100%' => false]);

        $queries = function () {
            DB::flushQueryLog();
            DB::enableQueryLog();
            $this->getJson(MENU, $this->headers)->assertOk();

            return count(DB::getQueryLog());
        };
        $before = $queries();
        foreach (range(1, 6) as $i) {
            mkFood($this->shop, ['name' => "extra $i"], ['rice']);
        }
        expect($queries())->toBe($before);
    });

    it('answers an empty list for a shop with no food', function () {
        $this->getJson(MENU, bearer(mkShop()->user))->assertOk()
            ->assertExactJson(['data' => [], 'meta' => ['counts' => ['all' => 0, 'on' => 0, 'off' => 0, 'low_stock' => 0], 'low_stock_threshold' => 5]]);
    });
});

describe('tag suggestions', function () {
    beforeEach(function () {
        $active = mkShop();
        mkFood($active, [], ['rice', 'spicy']);
        mkFood($active, [], ['rice']);
        mkFood($active, ['is_active' => false], ['rice', 'ricebowl']); // not visible
        mkFood(mkShop(['is_active' => false]), [], ['rice', 'ricecake']); // shop not visible
        mkFood($active, [], ['hot pot'])->delete();                     // deleted
        mkTag('unused');
    });

    it('lists by visible-food count then name, 0-count tags included', function () {
        $this->getJson(TAGS, $this->headers)->assertOk()->assertExactJson(['data' => [
            ['name' => 'rice', 'slug' => 'rice', 'food_count' => 2],
            ['name' => 'spicy', 'slug' => 'spicy', 'food_count' => 1],
            ['name' => 'hot pot', 'slug' => 'hot-pot', 'food_count' => 0],
            ['name' => 'ricebowl', 'slug' => 'ricebowl', 'food_count' => 0],
            ['name' => 'ricecake', 'slug' => 'ricecake', 'food_count' => 0],
            ['name' => 'unused', 'slug' => 'unused', 'food_count' => 0],
        ]]);
    });

    it('matches a normalised prefix', function () {
        expect(array_column($this->getJson(TAGS.'?q=%20RICE', $this->headers)->json('data'), 'name'))->toBe(['rice', 'ricebowl', 'ricecake'])
            ->and(array_column($this->getJson(TAGS.'?q=hot%20%20p', $this->headers)->json('data'), 'name'))->toBe(['hot pot'])
            ->and($this->getJson(TAGS.'?q=ot', $this->headers)->json('data'))->toBe([])
            ->and($this->getJson(TAGS.'?q[]=x', $this->headers)->assertUnprocessable()->assertJsonValidationErrors('q'));
    });

    it('escapes LIKE wildcards in q', function () {
        expect($this->getJson(TAGS.'?q=%25', $this->headers)->json('data'))->toBe([])
            ->and($this->getJson(TAGS.'?q=_', $this->headers)->json('data'))->toBe([]);
    });

    it('returns at most 10', function () {
        foreach (range(1, 12) as $i) {
            mkTag("extra$i");
        }

        expect($this->getJson(TAGS, $this->headers)->json('data'))->toHaveCount(10);
    });
});

it('never leaks across shops in the list', function () {
    $other = Merchant::factory()->create();
    mkFood($other, ['name' => 'Theirs']);

    expect($this->getJson(MENU, $this->headers)->json('data'))->toBe([]);
});

it('rejects non-string name, description and tags with a 422, never a 500', function () {
    createFood($this, foodBody(['name' => ['x']]))->assertUnprocessable()->assertJsonValidationErrors('name');
    createFood($this, foodBody(['description' => ['x']]))->assertUnprocessable()->assertJsonValidationErrors('description');
    createFood($this, foodBody(['tags' => ['ok', ['x'], 5]]))->assertUnprocessable()->assertJsonValidationErrors(['tags.1', 'tags.2']);

    $id = createFood($this, foodBody())->json('data.id');
    $this->patchJson(MENU.'/'.$id, ['name' => ['x']], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('name');
    $this->patchJson(MENU.'/'.$id, ['tags' => [['x']]], $this->headers)->assertUnprocessable()->assertJsonValidationErrors('tags.0');
});

it('validates q on both endpoints: no control chars, valid UTF-8, at most 100 chars', function (string $url) {
    foreach (['a%00b', 'a%FFb', '%FF', 'a%0Ab', 'a%7Fb', str_repeat('a', 101)] as $bad) {
        $this->getJson($url.'?q='.$bad, $this->headers)->assertUnprocessable()->assertJsonValidationErrors('q');
    }
    $this->getJson($url.'?q='.str_repeat('a', 100), $this->headers)->assertOk();
})->with([MENU, TAGS]);

it('matches a literal % and _ in the food search', function () {
    foreach (['50% off', '500 off', 'a_b', 'axb'] as $name) {
        mkFood($this->shop, ['name' => $name]);
    }
    expect(menuNames($this, '?q=50%25'))->toBe(['50% off'])
        ->and(menuNames($this, '?q=a_b'))->toBe(['a_b']);
});

it('matches nothing for % and _ in the tag prefix', function () {
    mkTag('axb');
    expect($this->getJson(TAGS.'?q=a_b', $this->headers)->assertOk()->json('data'))->toBe([])
        ->and($this->getJson(TAGS.'?q=%25', $this->headers)->assertOk()->json('data'))->toBe([]);
});
