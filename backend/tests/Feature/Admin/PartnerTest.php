<?php

use App\Enums\Role;
use App\Filament\Resources\Partners\Pages\CreatePartner;
use App\Filament\Resources\Partners\Pages\EditPartner;
use App\Filament\Resources\Partners\Pages\ListPartners;
use App\Models\Accounts\Partner;
use App\Models\AdminAuditLog;
use App\Models\Merchant;
use App\Models\User;
use App\Notifications\InviteNotification;
use App\Services\Admin\Accounts;
use App\Services\Admin\Moderation;
use Illuminate\Database\QueryException;
use Illuminate\Support\Facades\Notification;
use Livewire\Livewire;

beforeEach(function () {
    Notification::fake();
    actingAsAdmin(mkAdmin());
});

function partnerForm(array $override = []): array
{
    return array_merge([
        'name' => 'Rahim Ali', 'email' => 'rahim@stall.test',
        'shop_name' => 'Nasi Lemak Corner', 'shop_phone' => '03-1234 5678', 'shop_email' => 'shop@stall.test',
        'shop_address' => 'Block A', 'shop_description' => 'Breakfast all day',
    ], $override);
}

it('creates the partner account and its shop in one go, listed, with an invite', function () {
    Livewire::test(CreatePartner::class)->fillForm(partnerForm())->call('create')->assertHasNoFormErrors();

    $user = User::where('email', 'rahim@stall.test')->firstOrFail();
    expect($user)->role->toBe(Role::Merchant)->email_verified_at->toBeNull()
        ->and($user->merchant)->name->toBe('Nasi Lemak Corner')->is_active->toBeTrue()->phone->toBe('03-1234 5678')
        ->and($user->merchant->hours()->count())->toBe(0)->and($user->merchant->foods()->count())->toBe(0);
    Notification::assertSentTo($user, InviteNotification::class);
});

it('rejects a shop name another stall has, whatever the case, and leaves no account behind', function () {
    mkShop(['name' => 'Nasi Lemak Corner']);

    Livewire::test(CreatePartner::class)->fillForm(partnerForm(['shop_name' => ' nasi LEMAK corner ']))->call('create')
        ->assertHasFormErrors(['shop_name']);

    expect(User::where('email', 'rahim@stall.test')->exists())->toBeFalse();
    expect(AdminAuditLog::count())->toBe(0);
});

it('validates the shop fields like the partner store API', function (string $field, mixed $value) {
    Livewire::test(CreatePartner::class)->fillForm(partnerForm([$field => $value]))->call('create')->assertHasFormErrors([$field]);
})->with([
    ['shop_name', 'x'], ['shop_name', str_repeat('n', 81)], ['shop_phone', 'call me'], ['shop_phone', '12345'],
    ['shop_email', 'not-an-email'], ['shop_address', str_repeat('a', 201)], ['shop_description', str_repeat('d', 501)],
    ['email', 'bad'],
]);

it('rejects an email that any account already uses', function () {
    $student = User::factory()->create(['email' => 'rahim@stall.test']);

    Livewire::test(CreatePartner::class)->fillForm(partnerForm(['email' => 'RAHIM@stall.test']))->call('create')->assertHasFormErrors(['email']);
});

it('rolls the account back when the shop cannot be saved', function () {
    $accounts = app(Accounts::class);

    expect(fn () => $accounts->create(Role::Merchant, ['name' => 'P', 'email' => 'p@stall.test'], ['name' => str_repeat('x', 300)]))
        ->toThrow(QueryException::class);

    expect(User::where('email', 'p@stall.test')->exists())->toBeFalse()->and(AdminAuditLog::count())->toBe(0);
    Notification::assertNothingSent();
});

it('deactivates a partner: shop hidden, tokens revoked, two audit entries', function () {
    $shop = mkShop();
    $partner = $shop->user;
    $partner->createToken('app');

    Livewire::test(ListPartners::class)->callTableAction('deactivate', Partner::find($partner->id))->assertNotified('Deactivated');

    expect($partner->fresh()->deactivated_at)->not->toBeNull()->and($partner->tokens()->count())->toBe(0)
        ->and($shop->fresh()->is_active)->toBeFalse();
    expect(AdminAuditLog::pluck('action')->sort()->values()->all())->toBe(['partner.deactivated', 'shop.unlisted']);
});

it('keeps an admin hide reason through deactivation and reactivation, and List again still works', function () {
    $shop = mkShop();
    app(Moderation::class)->hide($shop, 'Hygiene complaint');
    app(Accounts::class)->deactivate($shop->user);

    expect($shop->fresh())->is_active->toBeFalse()->unlisted_reason->toBe('Hygiene complaint')
        ->and(AdminAuditLog::where('action', 'shop.unlisted')->count())->toBe(0);

    app(Accounts::class)->reactivate($shop->user->fresh());
    expect($shop->fresh())->is_active->toBeFalse()->unlisted_reason->toBe('Hygiene complaint');

    app(Moderation::class)->restore($shop->fresh());
    expect($shop->fresh())->is_active->toBeTrue()->unlisted_reason->toBeNull();
});

it('reactivates a partner but leaves the shop hidden', function () {
    $shop = mkShop();
    app(Accounts::class)->deactivate($shop->user);

    Livewire::test(ListPartners::class)->callTableAction('reactivate', Partner::find($shop->user_id))->assertNotified('Reactivated');

    expect($shop->user->fresh()->deactivated_at)->toBeNull()->and($shop->fresh()->is_active)->toBeFalse();
    expect(AdminAuditLog::where('action', 'partner.reactivated')->count())->toBe(1)->and(AdminAuditLog::where('action', 'shop.unlisted')->count())->toBe(1);
});

it('shows every table column and searches by shop, partner and email', function () {
    $a = mkShop(['name' => 'Alpha Stall']);
    $b = mkShop(['name' => 'Beta Stall']);
    mkFood($a);
    mkFood($a);

    Livewire::test(ListPartners::class)
        ->assertTableColumnExists('merchant.name')->assertTableColumnExists('name')->assertTableColumnExists('email')
        ->assertTableColumnExists('status')->assertTableColumnExists('merchant.is_active')->assertTableColumnExists('foods_count')
        ->assertTableColumnExists('created_at')
        ->assertTableColumnStateSet('foods_count', 2, Partner::find($a->user_id))
        ->searchTable('Alpha')->assertCanSeeTableRecords([Partner::find($a->user_id)])->assertCanNotSeeTableRecords([Partner::find($b->user_id)])
        ->searchTable($b->user->email)->assertCanSeeTableRecords([Partner::find($b->user_id)])->assertCanNotSeeTableRecords([Partner::find($a->user_id)])
        ->searchTable($b->user->name)->assertCanSeeTableRecords([Partner::find($b->user_id)]);
});

it('filters by status', function () {
    $active = mkShop()->user;
    $invited = mkInvited();
    $off = mkShop()->user;
    $off->forceFill(['deactivated_at' => now()])->save();

    Livewire::test(ListPartners::class)
        ->filterTable('status', 'Invited')->assertCanSeeTableRecords([Partner::find($invited->id)])->assertCanNotSeeTableRecords([Partner::find($active->id), Partner::find($off->id)])
        ->filterTable('status', 'Active')->assertCanSeeTableRecords([Partner::find($active->id)])->assertCanNotSeeTableRecords([Partner::find($invited->id), Partner::find($off->id)])
        ->filterTable('status', 'Deactivated')->assertCanSeeTableRecords([Partner::find($off->id)])->assertCanNotSeeTableRecords([Partner::find($active->id)]);
});

it('edits the name and shop fields and audits only what changed', function () {
    $shop = mkShop(['name' => 'Old Name', 'address' => 'Same']);

    Livewire::test(EditPartner::class, ['record' => $shop->user_id])
        ->assertFormSet(['shop_name' => 'Old Name', 'shop_address' => 'Same'])
        ->fillForm(['shop_name' => 'New Name', 'name' => 'Renamed'])->call('save')->assertHasNoFormErrors();

    expect($shop->fresh()->name)->toBe('New Name')->and($shop->user->fresh()->name)->toBe('Renamed');
    expect(AdminAuditLog::where('action', 'shop.updated')->firstOrFail()->changes)->toBe(['name' => ['Old Name', 'New Name']]);
    expect(AdminAuditLog::where('action', 'partner.updated')->firstOrFail()->changes)->toHaveKey('name')->not->toHaveKey('email');
});

it('lets the shop keep its own name when editing', function () {
    $shop = mkShop(['name' => 'Mine']);

    Livewire::test(EditPartner::class, ['record' => $shop->user_id])->fillForm(['shop_name' => 'mine'])->call('save')->assertHasNoFormErrors();
});

it('changes the email only while Invited, then sends a new invite and kills the old link', function () {
    $invited = mkInvited();
    $accounts = app(Accounts::class);
    $accounts->resendInvite($invited);
    $old = inviteToken($invited);

    Livewire::test(EditPartner::class, ['record' => $invited->id])->fillForm(['email' => 'moved@stall.test'])->call('save')->assertHasNoFormErrors();

    $invited->refresh();
    expect($invited->email)->toBe('moved@stall.test');
    $this->assertDatabaseMissing('password_reset_tokens', ['email' => $invited->getOriginal('email') === 'moved@stall.test' ? 'x' : $invited->getOriginal('email')]);
    expect(inviteToken(Partner::find($invited->id)))->not->toBe($old); // the panel notifies the Partner view of the user
    expect(AdminAuditLog::where('action', 'partner.invite_resent')->count())->toBe(2);

    $active = mkShop()->user;
    Livewire::test(EditPartner::class, ['record' => $active->id])->assertFormFieldDisabled('email');
    Livewire::test(EditPartner::class, ['record' => $invited->id])->assertFormFieldEnabled('email');
});

it('says on the edit form that reactivation does not list the shop', function () {
    $shop = mkShop();

    Livewire::test(EditPartner::class, ['record' => $shop->user_id])->assertSee('does not list the shop again');
    expect(Merchant::count())->toBe(1);
});
