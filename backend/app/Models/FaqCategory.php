<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable(['name', 'position'])]
class FaqCategory extends Model
{
    /** @return HasMany<FaqEntry, $this> */
    public function entries(): HasMany
    {
        return $this->hasMany(FaqEntry::class)->orderBy('position')->orderBy('id');
    }
}
