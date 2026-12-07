<?php

use App\Models\FaqCategory;
use App\Models\FaqEntry;
use App\Services\Admin\Faq;

beforeEach(function () {
    FaqEntry::query()->delete();
    FaqCategory::query()->delete();
});

function faqCategory(string $name, int $position): FaqCategory
{
    return tap(new FaqCategory(['name' => $name, 'position' => $position]))->save();
}

function faqEntry(FaqCategory $category, string $question, int $position, bool $published = true): FaqEntry
{
    return tap(new FaqEntry(['faq_category_id' => $category->id, 'question' => $question, 'answer' => "Answer to {$question}", 'position' => $position, 'is_published' => $published]))->save();
}

it('serves the published FAQ in position order, in the contract shape, without auth', function () {
    $later = faqCategory('Payment', 2);
    $first = faqCategory('Ordering & pickup', 1);
    $second = faqEntry($first, 'Second?', 2);
    $one = faqEntry($first, 'First?', 1);
    $pay = faqEntry($later, 'Pay?', 1);

    $response = $this->getJson('/api/v1/faq')->assertOk();

    expect($response->json())->toBe(['data' => [
        ['id' => $first->id, 'name' => 'Ordering & pickup', 'entries' => [
            ['id' => $one->id, 'question' => 'First?', 'answer' => 'Answer to First?'],
            ['id' => $second->id, 'question' => 'Second?', 'answer' => 'Answer to Second?'],
        ]],
        ['id' => $later->id, 'name' => 'Payment', 'entries' => [['id' => $pay->id, 'question' => 'Pay?', 'answer' => 'Answer to Pay?']]],
    ]]);
});

it('leaves out unpublished entries and categories with none published', function () {
    $shown = faqCategory('Shown', 1);
    faqEntry($shown, 'Yes?', 1);
    faqEntry($shown, 'Draft?', 2, published: false);
    faqEntry(faqCategory('Drafts only', 2), 'Hidden?', 1, published: false);
    faqCategory('Empty', 3);

    $data = $this->getJson('/api/v1/faq')->assertOk()->json('data');

    expect(array_column($data, 'name'))->toBe(['Shown'])->and(array_column($data[0]['entries'], 'question'))->toBe(['Yes?']);
});

it('answers an empty list when nothing is published', function () {
    $this->getJson('/api/v1/faq')->assertOk()->assertExactJson(['data' => []]);
});

it('sets the public cache header', function () {
    $header = $this->getJson('/api/v1/faq')->assertOk()->headers->get('Cache-Control');

    expect($header)->toContain('public')->toContain('max-age=300')->not->toContain('private');
});

it('is throttled at 60 a minute per IP', function () {
    foreach (range(1, 60) as $i) {
        $this->getJson('/api/v1/faq')->assertOk();
    }

    $this->getJson('/api/v1/faq')->assertStatus(429);
});

it('shows a new admin entry straight away', function () {
    actingAsAdmin(mkAdmin());
    $category = app(Faq::class)->save(new FaqCategory, ['name' => 'About']);
    app(Faq::class)->save(new FaqEntry, ['faq_category_id' => $category->id, 'question' => 'New?', 'answer' => 'Yes.', 'is_published' => true]);

    $this->getJson('/api/v1/faq')->assertJsonPath('data.0.entries.0.question', 'New?');
});

