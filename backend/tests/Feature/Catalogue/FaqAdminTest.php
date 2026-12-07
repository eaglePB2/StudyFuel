<?php

use App\Filament\Resources\FaqCategories\Pages\ManageFaqCategories;
use App\Filament\Resources\FaqEntries\Pages\ManageFaqEntries;
use App\Models\AdminAuditLog;
use App\Models\FaqCategory;
use App\Models\FaqEntry;
use Filament\Actions\Testing\TestAction;
use Livewire\Livewire;

beforeEach(function () {
    FaqEntry::query()->delete(); // the migration seeds the app's own FAQ
    FaqCategory::query()->delete();
    actingAsAdmin(mkAdmin());
});

function mkCategory(string $name): FaqCategory
{
    return app(App\Services\Admin\Faq::class)->save(new FaqCategory, ['name' => $name]);
}

function mkEntry(FaqCategory $category, string $question, bool $published = true): FaqEntry
{
    return app(App\Services\Admin\Faq::class)->save(new FaqEntry, ['faq_category_id' => $category->id, 'question' => $question, 'answer' => 'An answer.', 'is_published' => $published]);
}

it('creates categories at the end, validates the name and audits', function () {
    Livewire::test(ManageFaqCategories::class)
        ->callAction(TestAction::make('create')->table(), ['name' => 'About'])->assertHasNoActionErrors()
        ->callAction(TestAction::make('create')->table(), ['name' => 'Payment'])->assertHasNoActionErrors();
    // A form with errors stays open, so each bad value gets a fresh page.
    foreach ([['About', 'unique'], ['', 'required'], [str_repeat('a', 61), 'max']] as [$name, $rule]) {
        Livewire::test(ManageFaqCategories::class)->callAction(TestAction::make('create')->table(), ['name' => $name])->assertHasActionErrors(['name' => $rule]);
    }

    expect(FaqCategory::orderBy('position')->pluck('name', 'position')->all())->toBe([1 => 'About', 2 => 'Payment']);
    expect(AdminAuditLog::where('action', 'faq.created')->count())->toBe(2);
});

it('renames a category and audits only the change', function () {
    $category = mkCategory('About');

    Livewire::test(ManageFaqCategories::class)->callTableAction('edit', $category, ['name' => 'About us'])->assertHasNoTableActionErrors();

    expect($category->fresh()->name)->toBe('About us');
    expect(AdminAuditLog::where('action', 'faq.updated')->sole()->changes)->toBe(['name' => ['About', 'About us']]);
});

it('creates, edits, publishes and deletes entries, each audited', function () {
    $category = mkCategory('About');

    Livewire::test(ManageFaqEntries::class)
        ->callAction(TestAction::make('create')->table(), ['faq_category_id' => $category->id, 'question' => 'What is it?', 'answer' => 'Food.', 'is_published' => true])->assertHasNoActionErrors();
    $entry = FaqEntry::sole();
    expect($entry->position)->toBe(1)->and($entry->is_published)->toBeTrue();

    Livewire::test(ManageFaqEntries::class)->callTableAction('edit', $entry, ['faq_category_id' => $category->id, 'question' => 'What is it?', 'answer' => 'Food.', 'is_published' => false]);
    expect($entry->fresh()->is_published)->toBeFalse();
    expect(AdminAuditLog::where('action', 'faq.updated')->sole()->changes)->toBe(['is_published' => [true, false]]);

    Livewire::test(ManageFaqEntries::class)->callTableAction('delete', $entry);
    expect(FaqEntry::count())->toBe(0)->and(AdminAuditLog::where('action', 'faq.deleted')->count())->toBe(1);
});

it('validates entry fields', function (array $data, string $field) {
    $category = mkCategory('About');

    Livewire::test(ManageFaqEntries::class)
        ->callAction(TestAction::make('create')->table(), $data + ['faq_category_id' => $category->id, 'question' => 'Q?', 'answer' => 'A.'])->assertHasActionErrors([$field]);
})->with([
    'no question' => [['question' => ''], 'question'],
    'long question' => [['question' => str_repeat('q', 201)], 'question'],
    'no answer' => [['answer' => ''], 'answer'],
    'long answer' => [['answer' => str_repeat('a', 2001)], 'answer'],
    'no category' => [['faq_category_id' => null], 'faq_category_id'],
]);

it('moves categories and entries up and down, renumbering, with an audit entry, and ignores the ends', function () {
    [$a, $b, $c] = [mkCategory('A'), mkCategory('B'), mkCategory('C')];
    $page = Livewire::test(ManageFaqCategories::class);

    $page->callTableAction('moveUp', $c);
    expect(FaqCategory::orderBy('position')->pluck('name')->all())->toBe(['A', 'C', 'B']);
    $page->callTableAction('moveDown', $a);
    expect(FaqCategory::orderBy('position')->pluck('name', 'position')->all())->toBe([1 => 'C', 2 => 'A', 3 => 'B']);
    $page->callTableAction('moveUp', $c->fresh())->callTableAction('moveDown', $b->fresh());
    expect(FaqCategory::orderBy('position')->pluck('name')->all())->toBe(['C', 'A', 'B'])->and(AdminAuditLog::where('action', 'faq.moved')->count())->toBe(2);

    [$q1, $q2] = [mkEntry($a, 'One'), mkEntry($a, 'Two')];
    $other = mkEntry($b, 'Elsewhere');
    Livewire::test(ManageFaqEntries::class)->callTableAction('moveUp', $q2);
    expect(FaqEntry::where('faq_category_id', $a->id)->orderBy('position')->pluck('question')->all())->toBe(['Two', 'One'])
        ->and($other->fresh()->position)->toBe(1); // another category is untouched
});

it('moves an entry to the end of the category it is moved to', function () {
    [$a, $b] = [mkCategory('A'), mkCategory('B')];
    $entry = mkEntry($a, 'One');
    mkEntry($b, 'Existing');

    Livewire::test(ManageFaqEntries::class)->callTableAction('edit', $entry, ['faq_category_id' => $b->id, 'question' => 'One', 'answer' => 'An answer.', 'is_published' => true]);

    expect($entry->fresh()->only('faq_category_id', 'position'))->toBe(['faq_category_id' => $b->id, 'position' => 2]);
});

it('refuses to delete a category that still has entries, and deletes an empty one', function () {
    $full = mkCategory('Full');
    mkEntry($full, 'Q?');
    $empty = mkCategory('Empty');

    Livewire::test(ManageFaqCategories::class)->callTableAction('delete', $full)->assertNotified('This category still has entries. Move or delete them first.');
    expect(FaqCategory::count())->toBe(2);

    Livewire::test(ManageFaqCategories::class)->callTableAction('delete', $empty);
    expect(FaqCategory::pluck('name')->all())->toBe(['Full']);
});

it('lists entries category by category, in order', function () {
    [$a, $b] = [mkCategory('A'), mkCategory('B')];
    $b2 = mkEntry($b, 'B1');
    $a1 = mkEntry($a, 'A1');

    Livewire::test(ManageFaqEntries::class)->assertCanSeeTableRecords([$a1, $b2], inOrder: true);
});

it('seeds the app\'s FAQ in the migration, in groups, and only once', function () {
    $migration = require database_path('migrations/2026_12_07_100100_create_faq_tables.php');
    FaqEntry::query()->delete();
    FaqCategory::query()->delete();

    $seed = new ReflectionMethod($migration, 'seed');
    $seed->invoke($migration);
    $seed->invoke($migration); // second run: nothing added

    expect(FaqCategory::orderBy('position')->pluck('name')->all())->toBe(['About', 'Ordering & pickup', 'Payment', 'Account'])
        ->and(FaqEntry::count())->toBe(7)->and(FaqEntry::where('is_published', false)->count())->toBe(0);
});
