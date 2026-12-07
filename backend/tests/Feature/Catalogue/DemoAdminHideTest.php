<?php

use App\Console\Dev\DemoAdminHide;
use App\Models\Food;
use App\Models\Merchant;
use App\Providers\AppServiceProvider;
use Database\Seeders\BrowseDemoSeeder;

it('hides one food of Kopi Corner as an admin would, idempotently, and restores it', function () {
    $this->seed(BrowseDemoSeeder::class);
    $shop = Merchant::where('name', DemoAdminHide::SHOP)->firstOrFail();

    $this->artisan('studyfuel:demo-admin-hide')->assertSuccessful();
    $hidden = Food::whereNotNull('admin_hidden_at')->get();
    expect($hidden)->toHaveCount(1)->and($hidden[0]->merchant_id)->toBe($shop->id)->and($hidden[0]->admin_hidden_reason)->toBe(DemoAdminHide::REASON);
    $firstStamp = $hidden[0]->admin_hidden_at;

    $this->artisan('studyfuel:demo-admin-hide')->assertSuccessful();
    expect(Food::whereNotNull('admin_hidden_at')->pluck('id')->all())->toBe([$hidden[0]->id])->and(Food::find($hidden[0]->id)->admin_hidden_at->equalTo($firstStamp))->toBeTrue();

    $this->getJson("/api/v1/partner/foods/{$hidden[0]->id}", bearer($shop->user))->assertJsonPath('data.admin_hidden.reason', DemoAdminHide::REASON);

    $this->artisan('studyfuel:demo-admin-hide --restore')->assertSuccessful();
    expect(Food::whereNotNull('admin_hidden_at')->count())->toBe(0);
});

it('fails with a hint when the demo shops are not seeded', function () {
    $this->artisan('studyfuel:demo-admin-hide')->assertFailed();
});

it('is registered only in local and testing', function () {
    expect(AppServiceProvider::devCommandsEnabled('production'))->toBeFalse()->and(AppServiceProvider::devCommandsEnabled('testing'))->toBeTrue();
});
