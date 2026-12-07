<?php

use App\Filament\Resources\Foods\Pages\ListFoods;
use App\Filament\Resources\Reviews\Pages\ListReviews;
use App\Filament\Resources\Shops\Pages\ListShops;
use App\Models\AdminAuditLog;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\Merchant;
use App\Notifications\CatalogueModerated;
use App\Services\Admin\AccountRuleException;
use App\Services\Admin\Accounts;
use App\Services\Admin\Moderation;
use Illuminate\Support\Facades\Notification;
use Livewire\Livewire;

beforeEach(function () {
    Notification::fake();
    $this->admin = mkAdmin();
    actingAsAdmin($this->admin);
    $this->shop = mkShop(['name' => 'Kopi Corner']);
    $this->food = mkFood($this->shop, ['name' => 'Nasi Lemak']);
    $this->mod = app(Moderation::class);
});

/** Per kind: how to find the subject, the Livewire page, and what the state looks like when hidden. */
dataset('kinds', [
    'shop' => [fn ($t) => $t->shop, ListShops::class, 'shop', 'listed', 'List again', fn (Merchant $m) => ! $m->is_active && $m->unlisted_reason],
    'food' => [fn ($t) => $t->food, ListFoods::class, 'food', 'restored', 'Restore', fn (Food $f) => $f->admin_hidden_at && $f->admin_hidden_reason],
    'review' => [fn ($t) => mkRating($t->food, 4, comment: 'Very good rice, a bit salty though'), ListReviews::class, 'review', 'unhidden', 'Unhide', fn (FoodRating $r) => $r->hidden_at && $r->hidden_reason],
]);

it('hides through the panel with a reason, audits it and does not mail by default', function (Closure $subject, string $page, string $kind, string $verb, string $label, Closure $isHidden) {
    $record = $subject($this);

    Livewire::test($page)->callTableAction('hide', $record, ['reason' => 'Breaks the house rules', 'email' => false])->assertNotified('Hidden');

    expect($isHidden($record->fresh()))->toBeTruthy();
    $entry = AdminAuditLog::where('action', "{$kind}.hidden")->sole();
    expect($entry->admin_id)->toBe($this->admin->id)->and($entry->subject_id)->toBe($record->id)
        ->and($entry->changes)->toBe(['hidden' => [false, true], 'reason' => [null, 'Breaks the house rules']]);
    Notification::assertNothingSent();
})->with('kinds');

it('restores through the panel with no reason and audits it', function (Closure $subject, string $page, string $kind, string $verb, string $label, Closure $isHidden) {
    $record = $subject($this);
    $this->mod->hide($record, 'Breaks the house rules');

    Livewire::test($page)->callTableAction('restore', $record->fresh(), ['email' => false])->assertNotified();

    expect($isHidden($record->fresh()))->toBeFalsy();
    expect(AdminAuditLog::where('action', "{$kind}.{$verb}")->sole()->changes)->toBe(['hidden' => [true, false], 'reason' => ['Breaks the house rules', null]]);
})->with('kinds');

it('requires a reason of 5 to 300 characters, in the form and in the service', function (Closure $subject, string $page, string $kind, string $verb, string $label, Closure $isHidden) {
    $record = $subject($this);

    foreach (['', 'abcd', str_repeat('x', 301)] as $reason) {
        Livewire::test($page)->callTableAction('hide', $record, ['reason' => $reason])->assertHasTableActionErrors(['reason']);
        expect(fn () => $this->mod->hide($record, $reason))->toThrow(AccountRuleException::class, 'reason of 5 to 300');
    }
    expect(AdminAuditLog::count())->toBe(0);
    Livewire::test($page)->callTableAction('hide', $record, ['reason' => str_repeat('x', 300)])->assertHasNoTableActionErrors();
})->with('kinds');

it('refuses to hide what is hidden and to restore what is not', function (Closure $subject, string $page, string $kind, string $verb, string $label, Closure $isHidden) {
    $record = $subject($this);

    expect(fn () => $this->mod->restore($record))->toThrow(AccountRuleException::class, 'not hidden');
    $this->mod->hide($record, 'Some reason');
    expect(fn () => $this->mod->hide($record, 'Some reason'))->toThrow(AccountRuleException::class, 'already hidden');
})->with('kinds');

it('mails the partner only when ticked and the account is active', function (Closure $subject, string $page, string $kind, string $verb, string $label, Closure $isHidden) {
    $record = $subject($this);
    $partner = $this->shop->user;

    Livewire::test($page)->callTableAction('hide', $record, ['reason' => 'Misleading photo', 'email' => true]);

    Notification::assertSentTo($partner, CatalogueModerated::class, function (CatalogueModerated $n) use ($partner) {
        $text = (string) $n->toMail($partner)->render();

        return $n->hidden && $n->reason === 'Misleading photo'
            && ! str_contains($text, $this->admin->email) && ! str_contains($text, $this->admin->name);
    });
    Notification::assertCount(1);
})->with('kinds');

it('does not mail a deactivated or invited partner even when ticked', function () {
    $this->shop->user->forceFill(['deactivated_at' => now()])->save();
    $this->mod->hide($this->food, 'Misleading photo', email: true);

    $invited = mkInvited();
    $this->mod->hide(mkFood($invited->merchant), 'Misleading photo', email: true);

    Notification::assertNothingSent();
});

it('says what was hidden, why, and how to object, with a restore mail that has no reason', function () {
    $partner = $this->shop->user;
    $this->mod->hide($this->food, 'Misleading photo', email: true);
    $this->mod->restore($this->food->fresh(), email: true);

    $sent = Notification::sent($partner, CatalogueModerated::class);
    $hide = $sent->first()->toMail($partner)->render();
    $restore = $sent->last()->toMail($partner)->render();

    expect((string) $hide)->toContain('Nasi Lemak')->toContain('Misleading photo')->toContain('Contact the StudyFuel team if you think this is a mistake')
        ->and((string) $restore)->toContain('restored')->not->toContain('Reason:');
});

it('describes a review by its first 80 characters and the food', function () {
    $rating = mkRating($this->food, 4, comment: str_repeat('a', 100));
    $this->mod->hide($rating, 'Not allowed here', email: true);

    $n = Notification::sent($this->shop->user, CatalogueModerated::class)->sole();

    expect($n->what)->toContain('Nasi Lemak')->toContain(str_repeat('a', 77).'...')->not->toContain(str_repeat('a', 81));
});

it('refreshes the food rating cache when a review is hidden and unhidden', function () {
    $keep = mkRating($this->food, 5);
    $drop = mkRating($this->food, 1);
    $this->food->refreshRating();
    expect($this->food->fresh()->rating_average)->toBe(3.0)->and($this->food->fresh()->rating_count)->toBe(2);

    Livewire::test(ListReviews::class)->callTableAction('hide', $drop, ['reason' => 'Abusive review']);
    expect($this->food->fresh()->rating_average)->toBe(5.0)->and($this->food->fresh()->rating_count)->toBe(1);

    Livewire::test(ListReviews::class)->callTableAction('restore', $drop->fresh(), ['email' => false]);
    expect($this->food->fresh()->rating_average)->toBe(3.0)->and($this->food->fresh()->rating_count)->toBe(2);
    expect($keep->fresh()->hidden_at)->toBeNull();
});

it('refreshes the cache of a removed food too', function () {
    $rating = mkRating($this->food, 2);
    $this->food->refreshRating();
    $this->food->delete();

    $this->mod->hide($rating, 'Abusive review');

    expect(Food::withTrashed()->find($this->food->id)->rating_count)->toBe(0);
});

it('lets a student rating update refresh the cache through the same method', function () {
    $order = mkSale($this->shop, '2026-12-02 10:00:00', [[$this->food, 1]]);
    $student = $order->user;
    $this->signOut(); // actingAs() would override the bearer token

    $this->putJson('/api/v1/order-items/'.lineOf($order)->id.'/rating', ['stars' => 4], bearer($student))->assertOk();

    expect($this->food->fresh()->rating_average)->toBe(4.0)->and($this->food->fresh()->rating_count)->toBe(1);
});

it('cannot hide or restore a removed food, and offers no action for it', function () {
    $this->food->delete();
    $trashed = Food::withTrashed()->find($this->food->id);

    expect(fn () => $this->mod->hide($trashed, 'Some reason'))->toThrow(AccountRuleException::class, 'removed food');
    Livewire::test(ListFoods::class)->assertTableActionHidden('hide', $trashed)->assertTableActionHidden('restore', $trashed);
});

it('hides a shop from students and keeps the partner informed', function () {
    $this->mod->hide($this->shop, 'Hygiene complaint');
    $this->signOut();

    $this->getJson("/api/v1/merchants/{$this->shop->id}", browseHeaders())->assertNotFound();
    $this->getJson('/api/v1/partner/store', bearer($this->shop->user))->assertOk()
        ->assertJsonPath('data.admin_hidden', ['reason' => 'Hygiene complaint']);
});

it('sets the reason on partner deactivation and keeps the shop hidden after reactivation until listed again', function () {
    $accounts = app(Accounts::class);
    $partner = $this->shop->user;

    $accounts->deactivate($partner);
    expect($this->shop->fresh()->unlisted_reason)->toBe('Partner account deactivated')->and($this->shop->fresh()->is_active)->toBeFalse();

    expect(fn () => $this->mod->restore($this->shop->fresh()))->toThrow(AccountRuleException::class, 'Reactivate the partner first');
    Livewire::test(ListShops::class)->callTableAction('restore', $this->shop->fresh())->assertNotified('Reactivate the partner first.');
    expect($this->shop->fresh()->is_active)->toBeFalse();

    $accounts->reactivate($partner);
    expect($this->shop->fresh()->is_active)->toBeFalse();

    Livewire::test(ListShops::class)->callTableAction('restore', $this->shop->fresh(), ['email' => false]);
    expect($this->shop->fresh()->is_active)->toBeTrue()->and($this->shop->fresh()->unlisted_reason)->toBeNull();
    expect(AdminAuditLog::where('action', 'shop.listed')->count())->toBe(1);
});

it('refuses to hide a shop that is already unlisted because its partner was deactivated', function () {
    app(Accounts::class)->deactivate($this->shop->user);

    Livewire::test(ListShops::class)->assertTableActionHidden('hide', $this->shop->fresh());
});

