<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Casts\Attribute;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Spatie\MediaLibrary\HasMedia;
use Spatie\MediaLibrary\InteractsWithMedia;
use Spatie\Image\Manipulations;
use Spatie\MediaLibrary\MediaCollections\Models\Media;

class Partner extends Model implements HasMedia
{
    use HasFactory, SoftDeletes, InteractsWithMedia;
    public function products()
    {

        //Only Select the id and name in the product table
        return $this->hasMany(Product::class, 'partner_id')->select('id', 'name', 'description', 'quantity','price', 'tags','capsule_image', 'product_status_id', 'partner_id', 'created_at', 'updated_at', 'deleted_at')
        ->withTrashed()
        ->with([
            'product_status:id,name', // Select the columns you want from the product_status table
        ]);
    }

    public function orders()
    {
        return $this->hasManyThrough(Order::class, Product::class, 'partner_id', 'product_id', 'id', 'id');
    }

    public function orderItems()
    {
        return $this->hasMany(OrderItem::class, 'partner_id');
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

    public function registerMediaConversions(Media $media = null): void
    {
        $this
            ->addMediaConversion('preview')
            ->fit(Manipulations::FIT_CROP, 300, 300)
            ->nonQueued();
    }

    protected function avatar(): Attribute
    {
        return Attribute::make(
            get: function ($value) {
                $file = $this->getFirstMedia('avatar');
                if ($file) {
                    $file->ori_img = $file->getUrl();
                    // $file->thumbnail = $file->getUrl('thumb');
                    $file->preview = $file->getUrl('preview');
                }
                return $file;
            },
        );
    }
}
