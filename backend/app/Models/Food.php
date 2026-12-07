<?php

namespace App\Models;

use Database\Factories\FoodFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\SoftDeletes;

#[Fillable(['merchant_id', 'name', 'description', 'price_sen', 'stock', 'image_path', 'is_active', 'rating_average', 'rating_count'])]
class Food extends Model
{
    /** @use HasFactory<FoodFactory> */
    use HasFactory, SoftDeletes;

    /** Laravel would pluralise "Food" to "food". */
    protected $table = 'foods';

    /** @return array<string, string> */
    protected function casts(): array
    {
        return [
            'price_sen' => 'integer',
            'stock' => 'integer',
            'is_active' => 'boolean',
            'rating_average' => 'float',
            'rating_count' => 'integer',
            'admin_hidden_at' => 'datetime',
        ];
    }

    /** On the menu: the stall's switch is on and no admin hid it. Soft-deleted foods are already scoped out. @param Builder<Food> $query */
    public function scopeOnMenu(Builder $query): void
    {
        $query->where('foods.is_active', true)->whereNull('foods.admin_hidden_at');
    }

    /** What students may see and order (docs/admin/af-p2-catalogue.md): on the menu, in a listed shop. @param Builder<Food> $query */
    public function scopeVisibleToStudents(Builder $query): void
    {
        $query->onMenu()->whereHas('merchant', fn (Builder $m) => $m->where('is_active', true));
    }

    /** Recompute the cached rating from the visible ratings. Call inside the transaction that changed a rating, after locking this food. */
    public function refreshRating(): void
    {
        $stats = FoodRating::query()->where('food_id', $this->id)->whereNull('hidden_at')
            ->selectRaw('count(*) as n, coalesce(round(avg(stars), 2), 0) as average')->first();
        $values = ['rating_count' => $stats->n, 'rating_average' => $stats->average];
        $this->newQueryWithoutScopes()->whereKey($this->id)->update($values); // no updated_at touch, and trashed foods too
        $this->forceFill($values)->syncOriginal();
    }

    /** @return BelongsTo<Merchant, $this> */
    public function merchant(): BelongsTo
    {
        return $this->belongsTo(Merchant::class);
    }

    /** @return BelongsToMany<Tag, $this> */
    public function tags(): BelongsToMany
    {
        return $this->belongsToMany(Tag::class, 'food_tag');
    }
}
