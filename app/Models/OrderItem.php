<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class OrderItem extends Model
{
    use HasFactory;

    public function order_status()
    {
        return $this->belongsTo(OrderStatus::class, 'order_status_id');
    }

    public function products()
    {
        return $this->belongsTo(Product::class, 'product_id');
    }

    public function order()
    {
        return $this->belongsTo(Order::class, 'order_id')->with('member');
    }

    public function partner()
    {
        return $this->belongsTo(Partner::class, 'partner_id')->select("id", "shop_name","address","shop_phone");
    }

    public function rating()
    {
        return $this->hasMany(Rating::class, 'order_item_id');
    }
}
