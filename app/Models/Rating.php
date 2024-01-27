<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Rating extends Model
{
    use HasFactory;

    public function products()
    {
        return $this->belongsTo(Product::class, 'product_id');
    }

    public function members()
    {
        return $this->belongsTo(Member::class, 'member_id')->select('id','username', 'email', 'phone');
    }

    public function orderItems()
    {
        return $this->belongsTo(OrderItem::class, 'order_item_id');
    }
}
