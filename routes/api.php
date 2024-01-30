<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\RatingController;
use App\Http\Controllers\API\OrderController;
use App\Http\Controllers\API\ToPayController;
use App\Http\Controllers\API\MemberController;
use App\Http\Controllers\API\PartnerController;
use App\Http\Controllers\API\ProductController;
use App\Http\Controllers\API\CartItemController;
use App\Http\Controllers\API\OrderStatusController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

// https://studyfuel-laravel.test/api/{prefix}/{prefix}/{route}

Route::group(['prefix' => 'studyfuel'], function () {
    Route::group(['prefix' => 'products'], function () {
        Route::get('/view', [ProductController::class, 'index']);    //studyfuel/products/view
        Route::get('/viewactivated', [ProductController::class, 'productIndex']);   //studyfuel/products/view
        Route::get('/top10tags', [ProductController::class, 'getTopTags']);   //studyfuel/products/top10tags
        Route::get('{product}/show', [ProductController::class, 'show']); //studyfuel/products/{product}/show
    });
    Route::group(['prefix' => 'partner'], function () {
        Route::get('/view', [PartnerController::class, 'index']);     //studyfuel/partner/view
        Route::get('/viewactivated', [PartnerController::class, 'partnerIndex']);     //studyfuel/partner/view
        Route::get('{partner}/show', [PartnerController::class, 'show']); //studyfuel/partner/{partner}/show
    });

    Route::group(['prefix' => 'member'], function () {
        Route::post('/register', [MemberController::class, 'store']); //studyfuel/member/register
        Route::post('/update', [MemberController::class, 'update']); //studyfuel/member/update
    });
    //studyfuel/member/register

    Route::group(['prefix' => 'order'], function () {
        Route::post('/index', [OrderController::class, 'index']); //studyfuel/order/index
        Route::post('/{order}/show', [OrderController::class, 'show']); //studyfuel/order/{order}/show
        Route::post('/create', [OrderController::class, 'store']); //studyfuel/order/create
        Route::post('/qrorder/update', [OrderController::class, 'updateQR']); //studyfuel/order/{order}/update
    });

    Route::group(['prefix' => 'topay'], function(){
        Route::post('/store', [ToPayController::class, 'store']); //studyfuel/topay/store
        Route::post('/update', [ToPayController::class, 'update']); //studyfuel/topay/update
    });

    Route::group(['prefix' => 'cart'], function(){
        Route::post('/index', [CartItemController::class, 'index']); //studyfuel/cart/index
        Route::post('/store', [CartItemController::class, 'store']); //studyfuel/cart/store
        Route::post('/{cartitem}/update', [CartItemController::class, 'update']); //studyfuel/cart/{cartitem}/update
        Route::post('/{cartitem}/delete', [CartItemController::class, 'destroy']); //studyfuel/cart/delete
    });

    Route::group(['prefix' => 'rating'], function () {
        Route::post('/store', [RatingController::class, 'store']); //studyfuel/rating/store
        Route::post('{rating}/update', [RatingController::class, 'update']); //studyfuel/rating/update
    });
});


Route::group(['prefix' => 'merchantfuel'], function () {
    Route::group(['prefix' => 'products'], function () {
        Route::get('/view', [ProductController::class, 'index']);   //merchantfuel/products/view
        Route::get('/viewactivated', [ProductController::class, 'productIndex']);   //merchantfuel/products/viewactivated
        Route::get('/viewproductstatus', [ProductController::class, 'productStatus']);   //merchantfuel/products/viewproductstatus
        Route::get('{product}/show', [ProductController::class, 'show']); //merchantfuel/products/{product}/show
        Route::post('/create', [ProductController::class, 'store']); //merchantfuel/products/create
        Route::post('/{product}/update', [ProductController::class, 'update']); //merchantfuel/products/{product}/update
        Route::post('/{product}/updateStatus', [ProductController::class, 'updateStatus']); //merchantfuel/products/{product}/updateStatus
        Route::post('/Trashed', [ProductController::class, 'showTrash']); //merchantfuel/products/Trashed
        Route::post('{product}/delete', [ProductController::class, 'destroy']); //merchantfuel/products/{product}/delete
    });

    Route::group(['prefix' => 'partner'], function () {
        Route::post('/dashboard', [PartnerController::class, 'dashboard']); //merchantfuel/partner/dashboard
        Route::post('/ratingDetails', [PartnerController::class, 'ratingDetail']); //merchantfuel/partner/ratingDetails
        Route::post('/show', [PartnerController::class, 'show']); //merchantfuel/partner/show
        Route::post('{partner}/update', [PartnerController::class, 'update']); //merchantfuel/partner/{partner}/update
        Route::post('{partner}/updatePartnerStatus', [PartnerController::class, 'updatePartnerStatus']); //merchantfuel/partner/{partner}/updateIsbreak
        Route::post('{partner}/uploadImage', [PartnerController::class, 'uploadImage']); //merchantfuel/partner/{partner}/uploadImage
        Route::post('{partner}/getRandomCode', [PartnerController::class, 'getRandomCode']); //merchantfuel/partner/{partner}/getRandomCode
        Route::post('{partner}/regenerateCode', [PartnerController::class, 'regenerateQRcode']); //merchantfuel/partner/regenerateCode
    });

    Route::group(['prefix' => 'order'], function(){
        Route::post('/index', [OrderController::class, 'getIndexForPartner']); //merchantfuel/orders/index
        Route::post('/{orderitem}/update', [OrderController::class, 'update']); //merchantfuel/orders/{order}/update
    });

    Route::group(['prefix' => 'orderstatus'], function () {
        Route::get('/list', [OrderStatusController::class, 'index']); //merchantfuel/orderstatus/list
    });
});
