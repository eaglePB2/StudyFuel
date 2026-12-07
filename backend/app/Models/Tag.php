<?php

namespace App\Models;

use Database\Factories\TagFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;

#[Fillable(['name', 'slug'])]
class Tag extends Model
{
    /** @use HasFactory<TagFactory> */
    use HasFactory;

    public $timestamps = false;

    /** Trim, collapse inner whitespace, lowercase: the form tags are stored and searched in. */
    public static function normalise(string $name): string
    {
        return mb_strtolower(trim(preg_replace('/\s+/u', ' ', $name)));
    }

    /** The partner tag input's rule for an already normalised name: letters and digits, single spaces, 2-24 characters. */
    public static function isValidName(string $name): bool
    {
        return preg_match('/^[a-z0-9]+( [a-z0-9]+)*$/', $name) === 1 && mb_strlen($name) >= 2 && mb_strlen($name) <= 24;
    }

    /** @return BelongsToMany<Food, $this> */
    public function foods(): BelongsToMany
    {
        return $this->belongsToMany(Food::class, 'food_tag');
    }
}
