<?php

namespace App\Services\Admin;

use App\Models\Tag;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/** Tag cleanup (docs/admin/af-p2-catalogue.md): each change and its audit entry share one transaction. */
class Tags
{
    public function __construct(private readonly Audit $audit) {}

    /** Same normalising and rules as the partner tag input; the slug follows the name. */
    public function rename(Tag $tag, string $name): void
    {
        DB::transaction(function () use ($tag, $name): void {
            $this->lock($tag);
            $name = Tag::normalise($name);
            if (! Tag::isValidName($name)) {
                throw new AccountRuleException('A tag must be 2-24 letters or digits, with single spaces between words.');
            }
            $slug = Str::slug($name);
            if (Tag::query()->whereKeyNot($tag->id)->where(fn ($q) => $q->where('slug', $slug)->orWhere('name', $name))->exists()) {
                throw new AccountRuleException('Another tag already uses this name.');
            }

            $old = $tag->only(['name', 'slug']);
            $tag->update(['name' => $name, 'slug' => $slug]);
            $changes = Audit::diff($old, $tag->only(['name', 'slug']));
            $changes && $this->audit->record('tag.renamed', $tag, $changes);
        });
    }

    /** Moves the food links of $source to $target (skipping foods that already have $target), then deletes $source. Returns the links moved. */
    public function merge(Tag $source, Tag $target): int
    {
        if ($source->is($target)) {
            throw new AccountRuleException('Pick a different tag to merge into.');
        }

        return DB::transaction(function () use ($source, $target): int {
            Tag::query()->whereKey([$source->id, $target->id])->orderBy('id')->lockForUpdate()->get()->count() === 2
                || throw new AccountRuleException('One of the tags no longer exists.');

            $moved = DB::table('food_tag')->where('tag_id', $source->id)
                ->whereNotIn('food_id', DB::table('food_tag')->where('tag_id', $target->id)->select('food_id'))
                ->update(['tag_id' => $target->id]);
            $source->delete(); // the links left over were duplicates; they cascade away

            $this->audit->record('tag.merged', $target, ['merged' => [$source->name, $target->name], 'links_moved' => [null, $moved]]);

            return $moved;
        });
    }

    public function delete(Tag $tag): void
    {
        DB::transaction(function () use ($tag): void {
            $this->lock($tag);
            $uses = DB::table('food_tag')->where('tag_id', $tag->id)->count();
            $tag->delete(); // the links cascade
            $this->audit->record('tag.deleted', $tag, ['name' => [$tag->name, null], 'foods' => [$uses, null]]);
        });
    }

    private function lock(Tag $tag): void
    {
        $tag->setRawAttributes(Tag::query()->whereKey($tag->id)->lockForUpdate()->firstOrFail()->getAttributes(), true);
    }
}
