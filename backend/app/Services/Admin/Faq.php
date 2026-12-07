<?php

namespace App\Services\Admin;

use App\Models\FaqCategory;
use App\Models\FaqEntry;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;

/** Every FAQ write (categories and entries alike), each with its audit entry (`faq.<created|updated|deleted|moved>`). */
class Faq
{
    public function __construct(private readonly Audit $audit) {}

    /** Creates (at the end of its list) or updates a category or entry. @param array<string, mixed> $data */
    public function save(Model $item, array $data): Model
    {
        return DB::transaction(function () use ($item, $data): Model {
            $item->fill($data);
            $isNew = ! $item->exists;
            $moveToEnd = $item instanceof FaqEntry && $item->isDirty('faq_category_id');
            $moveToEnd && $item->position = $this->siblings($item)->max('position') + 1;
            $isNew && $item->position ??= $this->siblings($item)->max('position') + 1;

            $changes = Audit::diff($item->getOriginal(), $item->getDirty());
            $item->save();
            ($isNew || $changes) && $this->audit->record($isNew ? 'faq.created' : 'faq.updated', $item, $changes);

            return $item;
        });
    }

    public function delete(Model $item): void
    {
        DB::transaction(function () use ($item): void {
            if ($item instanceof FaqCategory && $item->entries()->exists()) {
                throw new AccountRuleException('This category still has entries. Move or delete them first.');
            }
            $item->delete();
            $this->audit->record('faq.deleted', $item, ['title' => [$item->name ?? $item->question, null]]);
        });
    }

    /** One step up (-1) or down (+1) among its siblings; the positions are renumbered 1..n. */
    public function move(Model $item, int $step): void
    {
        DB::transaction(function () use ($item, $step): void {
            $order = $this->siblings($item)->orderBy('position')->orderBy('id')->lockForUpdate()->get()->all();
            $i = array_search($item->getKey(), array_map(fn (Model $s) => $s->getKey(), $order), true);
            $j = $i + $step;
            if ($i === false || ! isset($order[$j])) {
                return; // already first or last
            }

            $before = $item->position;
            [$order[$i], $order[$j]] = [$order[$j], $order[$i]];
            foreach ($order as $k => $sibling) {
                $sibling->position !== $k + 1 && $sibling->update(['position' => $k + 1]);
            }
            $this->audit->record('faq.moved', $item, ['position' => [$before, $j + 1]]);
        });
    }

    /** @return Builder<Model> */
    private function siblings(Model $item): Builder
    {
        return $item instanceof FaqEntry ? FaqEntry::query()->where('faq_category_id', $item->faq_category_id) : FaqCategory::query();
    }
}
