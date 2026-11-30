<?php

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

const FOODS = '/api/v1/foods';

/** Food names from a /foods call, in response order. */
function foodNames($test, string $query = '', ?array $headers = null): array
{
    return $test->getJson(FOODS.($query === '' ? '' : "?{$query}"), $headers ?? browseHeaders())
        ->assertOk()->json('data.*.name');
}

it('returns the FoodSummary shape with pagination meta and links', function () {
    $shop = mkShop(['name' => 'Kopi Corner (demo)']);
    $food = mkFood($shop, ['name' => 'Nasi Lemak Ayam', 'price_sen' => 850, 'stock' => 5, 'rating_average' => 4.5, 'rating_count' => 12]);

    $response = $this->getJson(FOODS, browseHeaders())->assertOk();

    $response->assertJsonPath('data.0', [
        'id' => $food->id, 'name' => 'Nasi Lemak Ayam', 'price_sen' => 850, 'image_url' => null,
        'available' => true, 'rating' => ['average' => 4.5, 'count' => 12],
        'merchant' => ['id' => $shop->id, 'name' => 'Kopi Corner (demo)'],
    ]);
    expect($response->json('meta'))->toMatchArray(['current_page' => 1, 'last_page' => 1, 'per_page' => 20, 'total' => 1])
        ->and($response->json())->toHaveKey('links');
    expect($response->json('data.0.rating.average'))->toBeFloat()
        ->and($response->json('data.0.rating.count'))->toBeInt();
});

it('has rating null when nobody rated, an object otherwise', function () {
    $shop = mkShop();
    mkFood($shop, ['name' => 'Unrated']);
    mkFood($shop, ['name' => 'Rated', 'rating_average' => 3, 'rating_count' => 1]);

    $rows = collect($this->getJson(FOODS, browseHeaders())->json('data'))->keyBy('name');

    expect($rows['Unrated']['rating'])->toBeNull()
        ->and($rows['Rated']['rating'])->toEqual(['average' => 3, 'count' => 1]);
});

it('lists sold-out food as unavailable and hides inactive food and merchants', function () {
    $shop = mkShop();
    $closed = mkShop(['is_active' => false]);
    mkFood($shop, ['name' => 'Sold out', 'stock' => 0]);
    mkFood($shop, ['name' => 'Hidden food', 'is_active' => false]);
    mkFood($closed, ['name' => 'Hidden shop food']);

    $rows = $this->getJson(FOODS, browseHeaders())->assertOk()->json('data');

    expect($rows)->toHaveCount(1)
        ->and($rows[0]['name'])->toBe('Sold out')
        ->and($rows[0]['available'])->toBeFalse();
});

it('gives an absolute image_url when image_path is set', function () {
    Storage::fake('public', ['url' => 'http://localhost:8000/storage']); // same shape as config/filesystems.php
    mkFood(mkShop(), ['image_path' => 'foods/a.jpg']);

    expect($this->getJson(FOODS, browseHeaders())->json('data.0.image_url'))
        ->toBe('http://localhost:8000/storage/foods/a.jpg');
});

describe('q', function () {
    beforeEach(function () {
        $this->kopi = mkShop(['name' => 'Kopi Corner']);
        $this->mamak = mkShop(['name' => 'Mamak Express']);
        mkFood($this->kopi, ['name' => 'Nasi Lemak']);
        mkFood($this->kopi, ['name' => 'Teh Tarik']);
        mkFood($this->mamak, ['name' => 'Roti Canai']);
    });

    it('matches a food name substring', function () {
        expect(foodNames($this, 'q=lemak'))->toBe(['Nasi Lemak']);
    });

    it('matches case-insensitively', function () {
        expect(foodNames($this, 'q=NASI'))->toBe(['Nasi Lemak'])
            ->and(foodNames($this, 'q=tEh+TaRiK'))->toBe(['Teh Tarik']);
    });

    it('matches the merchant name', function () {
        expect(foodNames($this, 'q=mamak'))->toBe(['Roti Canai'])
            ->and(foodNames($this, 'q=kopi+corner&sort=name'))->toBe(['Nasi Lemak', 'Teh Tarik']);
    });

    it('trims the term, and a blank term filters nothing', function () {
        expect(foodNames($this, 'q='.urlencode('  roti  ')))->toBe(['Roti Canai'])
            ->and(foodNames($this, 'q='.urlencode('   ')))->toHaveCount(3);
    });

    it('returns nothing when the term matches nothing', function () {
        expect(foodNames($this, 'q=pizza'))->toBe([]);
    });

    it('treats % _ and backslash literally', function () {
        mkFood($this->kopi, ['name' => '100% Arabica']);
        mkFood($this->kopi, ['name' => 'Snake_Case Soup']);
        mkFood($this->kopi, ['name' => 'Back\\Slash']);

        expect(foodNames($this, 'q='.urlencode('%')))->toBe(['100% Arabica'])
            ->and(foodNames($this, 'q='.urlencode('_')))->toBe(['Snake_Case Soup'])
            ->and(foodNames($this, 'q='.urlencode('\\')))->toBe(['Back\\Slash'])
            ->and(foodNames($this, 'q='.urlencode('0%')))->toBe(['100% Arabica'])
            ->and(foodNames($this, 'q='.urlencode('e_C')))->toBe(['Snake_Case Soup']); // "e_C" is not a wildcard "e?C"
    });

    it('rejects a term longer than 100 characters', function () {
        $this->getJson(FOODS.'?q='.str_repeat('a', 101), browseHeaders())
            ->assertUnprocessable()->assertJsonValidationErrors('q');
        $this->getJson(FOODS.'?q='.str_repeat('a', 100), browseHeaders())->assertOk();
    });
});

describe('tags', function () {
    beforeEach(function () {
        $shop = mkShop();
        mkFood($shop, ['name' => 'A'], ['rice', 'spicy']);
        mkFood($shop, ['name' => 'B'], ['noodles']);
        mkFood($shop, ['name' => 'C'], ['spicy']);
        mkFood($shop, ['name' => 'D'], []);
    });

    it('matches any of the given slugs', function () {
        expect(foodNames($this, 'tags[]=rice&sort=name'))->toBe(['A'])
            ->and(foodNames($this, 'tags[]=rice&tags[]=noodles&sort=name'))->toBe(['A', 'B'])
            ->and(foodNames($this, 'tags[]=spicy&sort=name'))->toBe(['A', 'C']);
    });

    it('does not duplicate a food that matches several slugs', function () {
        expect(foodNames($this, 'tags[]=rice&tags[]=spicy&sort=name'))->toBe(['A', 'C']);
    });

    it('ignores unknown slugs next to known ones', function () {
        expect(foodNames($this, 'tags[]=rice&tags[]=nope&sort=name'))->toBe(['A']);
    });

    it('returns nothing when every given slug is unknown', function () {
        expect(foodNames($this, 'tags[]=nope&tags[]=nada'))->toBe([]);
    });

    it('validates the array', function () {
        $headers = browseHeaders();
        $this->getJson(FOODS.'?tags=rice', $headers)->assertUnprocessable()->assertJsonValidationErrors('tags');
        $this->getJson(FOODS.'?'.implode('&', array_map(fn ($i) => "tags[]=t$i", range(1, 21))), $headers)->assertUnprocessable();
        $this->getJson(FOODS.'?'.implode('&', array_map(fn ($i) => "tags[]=t$i", range(1, 20))), $headers)->assertOk();
        $this->getJson(FOODS.'?tags[]='.str_repeat('a', 51), $headers)->assertUnprocessable();
    });
});

it('filters by merchant_id', function () {
    $a = mkShop();
    $b = mkShop();
    mkFood($a, ['name' => 'From A']);
    mkFood($b, ['name' => 'From B']);

    expect(foodNames($this, "merchant_id={$a->id}"))->toBe(['From A'])
        ->and(foodNames($this, "merchant_id={$b->id}"))->toBe(['From B'])
        ->and(foodNames($this, 'merchant_id=999999'))->toBe([]);

    $this->getJson(FOODS.'?merchant_id=abc', browseHeaders())->assertUnprocessable()->assertJsonValidationErrors('merchant_id');
});

it('does not list an inactive merchant even when filtered by its id', function () {
    $closed = mkShop(['is_active' => false]);
    mkFood($closed);

    expect(foodNames($this, "merchant_id={$closed->id}"))->toBe([]);
});

describe('sort', function () {
    beforeEach(function () {
        $shop = mkShop();
        mkFood($shop, ['name' => 'banana', 'price_sen' => 500, 'rating_average' => 4.0, 'rating_count' => 3]);
        mkFood($shop, ['name' => 'Apple', 'price_sen' => 500, 'rating_average' => 4.0, 'rating_count' => 3]);   // ties with banana: name
        mkFood($shop, ['name' => 'cherry', 'price_sen' => 300, 'rating_average' => 4.0, 'rating_count' => 10]);  // same average, more ratings
        mkFood($shop, ['name' => 'Durian', 'price_sen' => 900, 'rating_average' => 4.8, 'rating_count' => 1]);   // best average
        mkFood($shop, ['name' => 'Eggfruit', 'price_sen' => 300]);                                               // unrated
    });

    it('defaults to popular: average desc, count desc, name asc', function () {
        $expected = ['Durian', 'cherry', 'Apple', 'banana', 'Eggfruit'];

        expect(foodNames($this))->toBe($expected)
            ->and(foodNames($this, 'sort=popular'))->toBe($expected);
    });

    it('sorts by name, case-insensitively', function () {
        expect(foodNames($this, 'sort=name'))->toBe(['Apple', 'banana', 'cherry', 'Durian', 'Eggfruit']);
    });

    it('sorts by price, ties by name', function () {
        expect(foodNames($this, 'sort=price'))->toBe(['cherry', 'Eggfruit', 'Apple', 'banana', 'Durian']);
    });

    it('breaks a full tie by id', function () {
        $shop = mkShop();
        $first = mkFood($shop, ['name' => 'same', 'price_sen' => 1]);
        $second = mkFood($shop, ['name' => 'same', 'price_sen' => 1]);

        $ids = $this->getJson(FOODS.'?sort=price&per_page=2', browseHeaders())->json('data.*.id');

        expect($ids)->toBe([$first->id, $second->id]);
    });

    it('rejects an unknown sort', function () {
        $this->getJson(FOODS.'?sort=cheapest', browseHeaders())->assertUnprocessable()->assertJsonValidationErrors('sort');
    });
});

describe('pagination', function () {
    it('validates per_page bounds', function (string $value, bool $ok) {
        $response = $this->getJson(FOODS.'?per_page='.$value, browseHeaders());

        $ok ? $response->assertOk() : $response->assertUnprocessable()->assertJsonValidationErrors('per_page');
    })->with([['0', false], ['51', false], ['abc', false], ['-1', false], ['1.5', false], ['1', true], ['50', true]]);

    it('defaults to 20 per page and honours per_page', function () {
        $shop = mkShop();
        foreach (range(1, 25) as $i) {
            mkFood($shop, ['name' => sprintf('food %02d', $i)]);
        }
        $headers = browseHeaders();

        $this->getJson(FOODS, $headers)->assertJsonCount(20, 'data')
            ->assertJsonPath('meta.per_page', 20)->assertJsonPath('meta.total', 25)->assertJsonPath('meta.last_page', 2);
        $this->getJson(FOODS.'?per_page=5', $headers)->assertJsonCount(5, 'data')->assertJsonPath('meta.last_page', 5);
    });

    it('serves page 2 and keeps the query in the links', function () {
        $shop = mkShop();
        foreach (range(1, 5) as $i) {
            mkFood($shop, ['name' => "food $i"]);
        }

        $response = $this->getJson(FOODS.'?sort=name&per_page=2&page=2', browseHeaders())->assertOk();

        expect($response->json('data.*.name'))->toBe(['food 3', 'food 4'])
            ->and($response->json('meta.current_page'))->toBe(2)
            ->and($response->json('links.next'))->toContain('sort=name')->toContain('per_page=2')->toContain('page=3');
    });

    it('returns an empty page past the end', function () {
        mkFood(mkShop());

        $this->getJson(FOODS.'?page=5', browseHeaders())->assertOk()->assertJsonCount(0, 'data')->assertJsonPath('meta.total', 1);
    });
});

it('combines filters', function () {
    $kopi = mkShop(['name' => 'Kopi Corner']);
    $mamak = mkShop(['name' => 'Mamak Express']);
    mkFood($kopi, ['name' => 'Spicy Rice', 'price_sen' => 900], ['rice', 'spicy']);
    mkFood($kopi, ['name' => 'Plain Rice', 'price_sen' => 500], ['rice']);
    mkFood($mamak, ['name' => 'Spicy Noodles'], ['noodles', 'spicy']);
    mkFood($kopi, ['name' => 'Hidden Rice', 'is_active' => false], ['rice']);

    expect(foodNames($this, "q=rice&tags[]=rice&merchant_id={$kopi->id}&sort=price"))->toBe(['Plain Rice', 'Spicy Rice'])
        ->and(foodNames($this, "q=spicy&tags[]=spicy&merchant_id={$kopi->id}"))->toBe(['Spicy Rice'])
        ->and(foodNames($this, 'q=express&tags[]=rice'))->toBe([])
        ->and(foodNames($this, 'q=kopi&tags[]=spicy&tags[]=noodles'))->toBe(['Spicy Rice']);
});

it('does not grow its query count with the number of rows', function () {
    $headers = browseHeaders();
    $this->getJson(FOODS, $headers)->assertOk(); // warm-up: the first request also touches the token's last_used_at
    $count = function () use ($headers): int {
        // Sanctum skips the last_used_at UPDATE when the previous request fell in the same wall-clock second.
        // Advance the clock so every measured request deterministically includes that token touch.
        $this->travel(2)->seconds();
        DB::flushQueryLog();
        DB::enableQueryLog();
        $this->getJson(FOODS.'?per_page=20&q=a&tags[]=rice&sort=popular', $headers)->assertOk();
        $n = count(DB::getQueryLog());
        DB::disableQueryLog();

        return $n;
    };
    $seed = function (int $shops) {
        foreach (range(1, $shops) as $_) {
            $shop = mkShop(['name' => 'Shop A']);
            foreach (range(1, 4) as $i) {
                mkFood($shop, ['name' => "Rice a$i"], ['rice']);
            }
        }
    };

    $seed(1);
    $few = $count();
    $seed(4);
    $many = $count();

    expect($many)->toBe($few)->and($many)->toBeLessThanOrEqual(15);
});

it('rejects invalid UTF-8 in q with 422', function (string $q) {
    $this->getJson(FOODS."?q={$q}", browseHeaders())
        ->assertStatus(422)->assertJsonValidationErrors('q');
})->with(['lone byte' => '%FF', 'overlong sequence' => '%C0%AF', 'truncated sequence' => 'ab%E2%82']);

it('rejects invalid UTF-8 in tags with 422', function () {
    $this->getJson(FOODS.'?tags[]=%FF', browseHeaders())
        ->assertStatus(422)->assertJsonValidationErrors('tags.0');
});

it('accepts valid multibyte UTF-8 in q', function () {
    $this->getJson(FOODS.'?q=caf%C3%A9', browseHeaders())->assertOk();
    $this->getJson(FOODS.'?q=%F0%9F%8D%9C', browseHeaders())->assertOk();
});
