<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Order extends Model
{
    use HasFactory;


    public function order_items()
    {
        return $this->hasMany(OrderItem::class, 'order_id')->with(['rating','partner']);
    }

    public function order_status()
    {
        return $this->belongsTo(OrderStatus::class, 'order_status_id');
    }

    public function payment_method()
    {
        return $this->belongsTo(Method::class, 'method_id');
    }

    public function member()
    {
        return $this->belongsTo(Member::class, 'member_id')->select('id', 'username', 'email', 'phone');
    }
}
