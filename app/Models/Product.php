<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Product extends Model
{
    use HasFactory,SoftDeletes;

    public function product_status(){

        //Only Select the id and name in the product_status table
        return $this->belongsTo(ProductStatus::class,'product_status_id')->select('id', 'name');

    }

    public function partner(){

        //Only Select the id and name in the partner table
        return $this->belongsTo(Partner::class,'partner_id')->select('id', 'firebase_token');

    }
}
