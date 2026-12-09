<?php

use App\Enums\OrderStatus;
use App\Enums\Role;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\User;
use Illuminate\Support\Facades\DB;

beforeEach(function () {
    freezeAt('10:00:00');
    $this->food = mkFood(mkShop());
});

/** A rating of `$this->food` by a new student named `$name`, `$minutesAgo` last updated. */
function review(object $test, string $name = 'Aina Rahman', ?string $comment = 'Tasty', int $minutesAgo = 0, array $attrs = []): FoodRating
{
    $user = User::factory()->create(['name' => $name, 'email' => 'secret.'.fake()->unique()->numerify('####').'@student.example.edu']);
    $item = lineOf(mkOrder($user, OrderStatus::Collected, [], $test->food));

    return FoodRating::factory()->forItem($item)->create(['comment' => $comment, 'updated_at' => now()->subMinutes($minutesAgo)] + $attrs);
}

it('is open to student, merchant and admin', function (?Role $role) {
    review($this);
    $user = $role ? userWithRole($role) : User::factory()->create();

    $this->getJson("/api/v1/foods/{$this->food->id}/reviews", bearer($user))->assertOk()->assertJsonCount(1, 'data');
})->with([null, Role::Merchant, Role::Admin]);

it('rejects anonymous, unverified and deactivated callers', function () {
    $url = "/api/v1/foods/{$this->food->id}/reviews";
    $this->getJson($url)->assertUnauthorized();
    $this->getJson($url, bearer(User::factory()->unverified()->create()))->assertForbidden()->assertJsonPath('code', 'email_unverified');
    $this->getJson($url, bearer(User::factory()->deactivated()->create()))->assertForbidden()->assertJsonPath('code', 'account_deactivated');
});

it('lists commented, visible ratings newest first, ties by id desc', function () {
    $old = review($this, minutesAgo: 60);
    $tieLow = review($this, minutesAgo: 10);
    $tieHigh = review($this, minutesAgo: 10);
    review($this, comment: null);
    review($this, attrs: ['hidden_at' => now()]);
    $new = review($this, minutesAgo: 1);

    $this->getJson("/api/v1/foods/{$this->food->id}/reviews", browseHeaders())->assertOk()
        ->assertJsonPath('data.*.id', [$new->id, $tieHigh->id, $tieLow->id, $old->id])
        ->assertJsonPath('meta.total', 4);
});

it('only lists the reviews of that food', function () {
    review($this);
    $other = mkFood(mkShop());
    $user = User::factory()->create();
    FoodRating::factory()->forItem(lineOf(mkOrder($user, OrderStatus::Collected, [], $other)))->create(['comment' => 'elsewhere']);

    $this->getJson("/api/v1/foods/{$this->food->id}/reviews", browseHeaders())->assertJsonCount(1, 'data');
});

it('pages 10 at a time', function () {
    foreach (range(1, 11) as $i) {
        review($this, minutesAgo: $i);
    }

    $url = "/api/v1/foods/{$this->food->id}/reviews";
    $this->getJson($url, browseHeaders())->assertOk()->assertJsonCount(10, 'data')->assertJsonPath('meta.per_page', 10)
        ->assertJsonStructure(['data', 'meta', 'links']);
    $this->getJson("{$url}?page=2", browseHeaders())->assertJsonCount(1, 'data');
});

it('answers 404 for a missing, inactive or inactive-shop food', function (string $case) {
    $food = match ($case) {
        'inactive food' => mkFood(mkShop(), ['is_active' => false]),
        'inactive shop' => mkFood(mkShop(['is_active' => false])),
        default => null,
    };
    if ($food) {
        FoodRating::factory()->forItem(lineOf(mkOrder(User::factory()->create(), OrderStatus::Collected, [], $food)))->create(['comment' => 'x']);
    }

    $this->getJson('/api/v1/foods/'.($food->id ?? 999999).'/reviews', browseHeaders())
        ->assertNotFound()->assertJsonPath('code', 'not_found');
})->with(['missing', 'inactive food', 'inactive shop']);

it('shapes a review and shortens the reviewer, never exposing the email', function () {
    $r = review($this, 'zoë ångström', 'Crispy and hot');

    $res = $this->getJson("/api/v1/foods/{$this->food->id}/reviews", browseHeaders())->assertOk();

    expect($res->json('data.0'))->toBe([
        'id' => $r->id, 'stars' => 4, 'comment' => 'Crispy and hot', 'reviewer' => 'zoë Å.',
        'created_at' => '2026-11-30T10:00:00+08:00', 'updated_at' => '2026-11-30T10:00:00+08:00',
    ])->and($res->getContent())->not->toContain('secret.')->not->toContain('@student');
});

it('runs a constant number of queries', function () {
    // Frozen before any request: Sanctum writes last_used_at only when the second changes, so a request
    // that crossed a second boundary cost one extra query and the counts flaked.
    $this->freezeSecond();
    $count = function () {
        DB::flushQueryLog();
        DB::enableQueryLog();
        $this->getJson("/api/v1/foods/{$this->food->id}/reviews", browseHeaders())->assertOk();

        return count(DB::getQueryLog());
    };
    review($this);
    $few = $count();
    foreach (range(1, 6) as $i) {
        review($this);
    }

    expect($count())->toBe($few);
});
