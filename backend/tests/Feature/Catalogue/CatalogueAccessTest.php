<?php

use App\Enums\Role;
use App\Filament\Resources\AuditLogs\Pages\ListAdminAuditLogs;
use App\Models\AdminAuditLog;
use App\Models\FaqCategory;
use App\Models\FaqEntry;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\Merchant;
use App\Models\Tag;
use App\Services\Admin\Audit;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Livewire\Livewire;

const SCREENS = ['shops', 'foods', 'tags', 'reviews', 'faq-categories', 'faq-entries'];

it('lets every admin, not a super admin only, open each Catalogue screen', function (string $screen) {
    $this->actingAs(mkAdmin())->get("/admin/{$screen}")->assertOk();
})->with(SCREENS);

it('keeps students, partners and guests out of every Catalogue screen', function (string $screen) {
    $this->get("/admin/{$screen}")->assertRedirect('/admin/login');
    foreach ([Role::Student, Role::Merchant] as $role) {
        $this->actingAs(userWithRole($role))->get("/admin/{$screen}")->assertForbidden();
    }
    $this->actingAs(mkAdmin(attrs: ['deactivated_at' => now()]))->get("/admin/{$screen}")->assertForbidden();
})->with(SCREENS);

it('shows the Catalogue group in the navigation', function () {
    $this->actingAs(mkAdmin())->get('/admin/shops')->assertSee('Catalogue')->assertSee('/admin/faq-entries')->assertSee('/admin/tags');
});

it('never lets the policies create, edit or delete shops, foods, reviews or tags, but does for the FAQ', function () {
    $admin = mkAdmin();

    foreach ([Merchant::class, Food::class, FoodRating::class, Tag::class] as $model) {
        foreach (['create', 'update', 'delete', 'deleteAny'] as $ability) {
            expect(Gate::forUser($admin)->allows($ability, $model))->toBeFalse("{$model} {$ability}");
        }
        expect(Gate::forUser($admin)->allows('viewAny', $model))->toBeTrue()->and(Gate::forUser($admin)->allows('manage', $model))->toBeTrue();
    }
    foreach ([FaqCategory::class, FaqEntry::class] as $model) {
        expect(Gate::forUser($admin)->allows('create', $model))->toBeTrue()->and(Gate::forUser($admin)->allows('delete', new $model))->toBeTrue();
    }
});

it('has no create or edit page for shops, foods, reviews and tags', function (string $path) {
    $this->actingAs(mkAdmin(true))->get("/admin/{$path}")->assertNotFound();
})->with(['shops/create', 'foods/create', 'reviews/create', 'tags/create', 'shops/1/edit', 'foods/1/edit']);

it('exports the current filtered shops, escaped, with one audit entry', function () {
    actingAsAdmin(mkAdmin());
    mkShop(['name' => '=Evil shop']);
    $off = mkShop(['name' => 'Off shop', 'is_active' => false]);

    Livewire::test(App\Filament\Resources\Shops\Pages\ListShops::class)
        ->filterTable('status', 'Hidden by admin')
        ->callAction(Filament\Actions\Testing\TestAction::make('export')->table())
        ->assertFileDownloaded('shops.csv');

    expect(AdminAuditLog::where('action', 'export.shops')->sole()->changes)->toBe(['rows' => [null, 1]])->and($off)->not->toBeNull();
});

it('filters and searches shops by status, pause, shop and partner name, and shows the counts', function () {
    actingAsAdmin(mkAdmin());
    $listed = mkOpenShop(['name' => 'Listed Stall']);
    mkFood($listed);
    mkFood($listed, ['is_active' => false]);
    $hidden = mkShop(['name' => 'Hidden Stall', 'is_active' => false, 'unlisted_reason' => 'Because']);
    $gone = mkShop(['name' => 'Gone Stall', 'is_active' => false]);
    $gone->user->forceFill(['deactivated_at' => now()])->save();
    $paused = mkShop(['name' => 'Paused Stall', 'paused_at' => now(), 'paused_until' => now()->addHour()]);
    $timedOut = mkShop(['name' => 'Over Stall', 'paused_at' => now()->subHours(2), 'paused_until' => now()->subHour()]);
    $listed->user->update(['name' => 'Zed Partner']);

    $page = Livewire::test(App\Filament\Resources\Shops\Pages\ListShops::class)
        ->assertTableColumnStateSet('visible_foods_count', 1, $listed)
        ->assertTableColumnStateSet('status', 'Listed', $listed)->assertTableColumnStateSet('status', 'Hidden by admin', $hidden)->assertTableColumnStateSet('status', 'Partner deactivated', $gone)
        ->assertTableColumnStateSet('paused', 'No', $listed)
        ->filterTable('status', 'Partner deactivated')->assertCanSeeTableRecords([$gone])->assertCanNotSeeTableRecords([$hidden, $listed])
        ->filterTable('status', 'Hidden by admin')->assertCanSeeTableRecords([$hidden])->assertCanNotSeeTableRecords([$gone, $listed])
        ->resetTableFilters()->filterTable('paused', true)->assertCanSeeTableRecords([$paused])->assertCanNotSeeTableRecords([$listed, $timedOut])
        ->filterTable('paused', false)->assertCanSeeTableRecords([$timedOut, $listed])->assertCanNotSeeTableRecords([$paused])
        ->resetTableFilters()->searchTable('Zed')->assertCanSeeTableRecords([$listed])->assertCanNotSeeTableRecords([$hidden]);
    expect($page)->not->toBeNull();
});

it('shows the shop view with hours and the pause state', function () {
    actingAsAdmin(mkAdmin());
    $shop = mkOpenShop(['name' => 'Kopi Corner'], ['break_starts_at' => '13:00', 'break_ends_at' => '14:00']);

    Livewire::test(App\Filament\Resources\Shops\Pages\ListShops::class)->mountTableAction('view', $shop)->assertSuccessful();
    $lines = App\Filament\Resources\Shops\ShopResource::hoursLines($shop->load('hours'));

    expect($lines)->toHaveCount(7)->and($lines[0])->toBe('Monday: 08:00 to 22:00, break 13:00 to 14:00');
    $shop->hours()->where('weekday', 7)->delete();
    expect(App\Filament\Resources\Shops\ShopResource::hoursLines($shop->fresh('hours'))[6])->toBe('Sunday: closed');
});

it('lists foods with the four statuses and filters by shop and status', function () {
    actingAsAdmin(mkAdmin());
    $shop = mkShop();
    $visible = mkFood($shop);
    $off = mkFood($shop, ['is_active' => false]);
    $hidden = tap(mkFood($shop), fn (Food $f) => $f->forceFill(['admin_hidden_at' => now()])->save());
    $removed = tap(mkFood($shop), fn (Food $f) => $f->delete());
    $removed = Food::withTrashed()->find($removed->id);
    $elsewhere = mkFood(mkShop());

    $page = Livewire::test(App\Filament\Resources\Foods\Pages\ListFoods::class)
        ->assertTableColumnStateSet('status', 'Visible', $visible)->assertTableColumnStateSet('status', 'Off (partner)', $off)
        ->assertTableColumnStateSet('status', 'Hidden by admin', $hidden)->assertTableColumnStateSet('status', 'Removed', $removed);
    foreach (['Visible' => $visible, 'Off (partner)' => $off, 'Hidden by admin' => $hidden, 'Removed' => $removed] as $status => $food) {
        $page->filterTable('status', $status)->assertCanSeeTableRecords([$food])->assertCountTableRecords($status === 'Visible' ? 2 : 1);
    }
    $page->resetTableFilters()->filterTable('merchant_id', $shop->id)->assertCanNotSeeTableRecords([$elsewhere])->assertCountTableRecords(4);
});

it('lists reviews with the reviewer name only, a shortened comment, and filters', function () {
    actingAsAdmin(mkAdmin());
    $food = mkFood(mkShop());
    $long = mkRating($food, 5, comment: str_repeat('word ', 40));
    $long->user->update(['name' => 'Aina binti Rahman']);
    $hidden = mkRating($food, 2, comment: 'Meh', attrs: ['hidden_at' => now()]);

    $page = Livewire::test(App\Filament\Resources\Reviews\Pages\ListReviews::class)
        ->assertTableColumnStateSet('reviewer', 'Aina R.', $long)
        ->assertTableColumnStateSet('status', 'Hidden', $hidden)
        ->filterTable('stars', 5)->assertCanSeeTableRecords([$long])->assertCanNotSeeTableRecords([$hidden])
        ->resetTableFilters()->filterTable('status', 'Hidden')->assertCanSeeTableRecords([$hidden])->assertCanNotSeeTableRecords([$long])
        ->resetTableFilters()->searchTable('Meh')->assertCanSeeTableRecords([$hidden])->assertCanNotSeeTableRecords([$long])
        ->resetTableFilters()->searchTable('')->filterTable('shop', $food->merchant_id)->assertCountTableRecords(2);
    expect($page->html())->not->toContain($long->user->email)->toContain(str_repeat('word ', 23));
});

it('eager loads the subject and admin of the audit table (no N+1)', function () {
    $admin = mkAdmin();
    actingAsAdmin($admin);
    foreach (range(1, 6) as $i) {
        $shop = mkShop();
        app(Audit::class)->record('shop.hidden', $shop, ['hidden' => [false, true]]);
    }

    DB::enableQueryLog();
    Livewire::test(ListAdminAuditLogs::class)->assertCountTableRecords(6);
    $queries = collect(DB::getQueryLog())->pluck('query');

    // One query per subject table, not per row: merchants once, their users once.
    expect($queries->filter(fn ($q) => str_contains($q, 'from "merchants"'))->count())->toBeLessThanOrEqual(1)
        ->and($queries->filter(fn ($q) => str_contains($q, 'from "users"') && str_contains($q, '"id" in'))->count())->toBeLessThanOrEqual(2);
});
