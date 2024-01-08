<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Spatie\MediaLibrary\HasMedia;
use Spatie\MediaLibrary\InteractsWithMedia;
use Spatie\Image\Manipulations;
use Spatie\MediaLibrary\MediaCollections\Models\Media;
use Illuminate\Database\Eloquent\Casts\Attribute;

class Product extends Model implements HasMedia
{
    use HasFactory, SoftDeletes, InteractsWithMedia;

    public function product_status(){

        //Only Select the id and name in the product_status table
        return $this->belongsTo(ProductStatus::class,'product_status_id')->select('id', 'name');

    }

    public function partner(){

        //Only Select the id and name in the partner table
        return $this->belongsTo(Partner::class,'partner_id');

    }

    public function registerMediaConversions(Media $media = null): void
    {
        $this
            ->addMediaConversion('preview')
            ->fit(Manipulations::FIT_CROP, 300, 300)
            ->nonQueued();
    }

    protected function productImage(): Attribute
    {
        return Attribute::make(
            get: function ($value) {
                $file = $this->getFirstMedia('productImage');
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
