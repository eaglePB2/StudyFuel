<?php

namespace App\Models;

use Database\Factories\FoodFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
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
        ];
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
