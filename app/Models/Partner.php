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

    public function orders()
    {
        return $this->hasManyThrough(Order::class, Product::class, 'partner_id', 'product_id', 'id', 'id');
    }

    public function days()
    {
        return $this->hasMany(Day::class, 'partner_id');
    }

    public function businesshour()
    {
        return $this->hasMany(BusinessHours::class, 'partner_id');
    }

    public function resthour(){
        return $this->hasMany(RestHours::class, 'partner_id');
    }

}
