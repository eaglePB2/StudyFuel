<?php

use App\Filament\Resources\Tags\Pages\ListTags;
use App\Models\AdminAuditLog;
use App\Models\Tag;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;

beforeEach(function () {
    actingAsAdmin(mkAdmin());
    $this->shop = mkShop();
});

it('lists tags with the number of foods using them, removed foods and hidden ones included, and searches by name', function () {
    mkFood($this->shop, [], ['rice']);
    mkFood($this->shop, ['is_active' => false], ['rice']);
    tap(mkFood($this->shop, [], ['rice']), fn ($f) => $f->delete());
    mkTag('noodles');

    Livewire::test(ListTags::class)
        ->assertTableColumnStateSet('foods_count', 3, Tag::where('name', 'rice')->first())
        ->assertTableColumnStateSet('foods_count', 0, Tag::where('name', 'noodles')->first())
        ->searchTable('nood')->assertCanSeeTableRecords([Tag::where('name', 'noodles')->first()])->assertCanNotSeeTableRecords([Tag::where('name', 'rice')->first()]);
});

it('renames a tag with the partner rules, regenerates the slug and audits it', function () {
    $tag = mkTag('nasi');

    Livewire::test(ListTags::class)->callTableAction('rename', $tag, ['name' => '  Fried   Rice '])->assertNotified('Renamed');

    expect($tag->fresh()->only('name', 'slug'))->toBe(['name' => 'fried rice', 'slug' => 'fried-rice']);
    expect(AdminAuditLog::where('action', 'tag.renamed')->sole()->changes)->toBe(['name' => ['nasi', 'fried rice'], 'slug' => ['nasi', 'fried-rice']]);
});

it('refuses a bad or taken name', function (string $name, string $message) {
    mkTag('rice');
    $tag = mkTag('nasi');

    Livewire::test(ListTags::class)->callTableAction('rename', $tag, ['name' => $name])->assertNotified($message);

    expect($tag->fresh()->name)->toBe('nasi')->and(AdminAuditLog::count())->toBe(0);
})->with([
    'taken' => ['Rice', 'Another tag already uses this name.'],
    'symbols' => ['rice!', 'A tag must be 2-24 letters or digits, with single spaces between words.'],
    'too short' => ['a', 'A tag must be 2-24 letters or digits, with single spaces between words.'],
]);

it('limits the rename form to 24 characters', function () {
    Livewire::test(ListTags::class)->callTableAction('rename', mkTag('nasi'), ['name' => str_repeat('a', 25)])->assertHasTableActionErrors(['name']);
});

it('merges with overlapping links without duplicates, deletes the source and audits the moved count', function () {
    $source = mkTag('rise');
    $target = mkTag('rice');
    $a = mkFood($this->shop, [], ['rise']);
    $b = mkFood($this->shop, [], ['rise', 'rice']); // already has the target
    $c = mkFood($this->shop, [], ['rise']);
    $d = mkFood($this->shop, [], ['rice']);

    Livewire::test(ListTags::class)->callTableAction('merge', $source, ['target' => $target->id])->assertNotified('Merged, 2 foods moved');

    expect(Tag::find($source->id))->toBeNull()
        ->and(DB::table('food_tag')->where('tag_id', $target->id)->pluck('food_id')->sort()->values()->all())->toBe(collect([$a->id, $b->id, $c->id, $d->id])->sort()->values()->all())
        ->and(DB::table('food_tag')->count())->toBe(4);
    $entry = AdminAuditLog::where('action', 'tag.merged')->sole();
    expect($entry->changes)->toBe(['merged' => ['rise', 'rice'], 'links_moved' => [null, 2]])->and($entry->subject_id)->toBe($target->id);
});

it('refuses to merge a tag into itself', function () {
    $tag = mkTag('rice');

    expect(fn () => app(App\Services\Admin\Tags::class)->merge($tag, $tag))->toThrow(App\Services\Admin\AccountRuleException::class);
    Livewire::test(ListTags::class)->assertTableActionExists('merge', record: $tag);
});

it('deletes a tag after showing its usage, drops the links and audits the count', function () {
    $tag = mkTag('spicy');
    $food = mkFood($this->shop, [], ['spicy', 'rice']);
    $tag = Tag::find($tag->id);

    Livewire::test(ListTags::class)
        ->assertTableActionExists('delete', fn (Filament\Actions\Action $a) => str_contains((string) $a->getModalDescription(), 'is used by 1 foods'), record: $tag)
        ->callTableAction('delete', $tag)->assertNotified('Deleted');

    expect(Tag::find($tag->id))->toBeNull()->and($food->fresh()->tags()->pluck('name')->all())->toBe(['rice']);
    expect(AdminAuditLog::where('action', 'tag.deleted')->sole()->changes)->toBe(['name' => ['spicy', null], 'foods' => [1, null]]);
});
