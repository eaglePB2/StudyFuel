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

    public function ratings()
    {
        return $this->hasMany(Rating::class, 'product_id');
    }

    public function rate()
    {
        return (double)$this->ratings()->avg('value') ?? 0.0;
    }

    public function product_status(){

        //Only Select the id and name in the product_status table
        return $this->belongsTo(ProductStatus::class,'product_status_id')->select('id', 'name');

    }

    public function partner(){
        return $this->belongsTo(Partner::class,'partner_id');
    }

    public function activatedPartner(){
        return $this->belongsTo(Partner::class, 'partner_id')->with(['days', 'businesshour', 'resthour'])
            ->whereHas('businesshour', function ($query) {
                $currentTime = now('Asia/Kuala_Lumpur');

                $query->where(function ($subQuery) use ($currentTime) {
                    // Check if the current time is within the business hours
                    $subQuery->where('start_time', '<=', $currentTime->format('H:i:s'))
                        ->where('end_time', '>=', $currentTime->format('H:i:s'));
                });
            })
            ->whereDoesntHave('resthour', function ($restQuery) {
                $currentTime = now('Asia/Kuala_Lumpur');

                // Access the business hour start and end times within the closure
                $restQuery->where('start_time', '<=', $currentTime->format('H:i:s'))
                    ->where('end_time', '>=', $currentTime->format('H:i:s'))
                    ->where('is_break', true); // Check if there is no break within business hours
            })
            ->whereHas('days', function ($dayQuery) {
                $currentTime = now('Asia/Kuala_Lumpur');
                $dayOfWeek = strtolower($currentTime->format('l'));
                $dayQuery->where('is_' . $dayOfWeek, 1);
            })
            ->where('is_break', false); // Add this condition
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
