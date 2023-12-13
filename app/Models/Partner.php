<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Partner extends Model
{
    use HasFactory, SoftDeletes;

    public function products()
    {

        //Only Select the id and name in the product table
        return $this->hasMany(Product::class, 'partner_id')->select('id', 'name', 'description', 'price', 'capsule_image', 'product_status_id', 'partner_id', 'created_at', 'updated_at', 'deleted_at')
        ->withTrashed()
        ->with([
            'product_status:id,name', // Select the columns you want from the product_status table
        ]);
    }

}
