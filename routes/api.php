<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\OrderController;
use App\Http\Controllers\API\MemberController;
use App\Http\Controllers\API\OrderStatusController;
use App\Http\Controllers\API\PartnerController;
use App\Http\Controllers\Api\ProductController;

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

Route::group(['prefix' => 'studyfuel'],function () {
    Route::group(['prefix' => 'products'],function () {
        Route::get('/view',[ProductController::class, 'index']);
        Route::get('{product}/show',[ProductController::class, 'show']);
    });
    Route::group(['prefix' => 'partner'],function () {
        Route::get('/view',[PartnerController::class, 'index']);
        Route::get('{partner}/show',[PartnerController::class,'show']);
    });

    Route::group(['prefix' => 'member'],function () {
        Route::post('/register',[MemberController::class, 'store']);
    });
    //studyfuel/member/register

    Route::group(['prefix'=>'order'],function (){
        Route::post('/index',[OrderController::class,'index']);
        Route::post('/{order}/show',[OrderController::class,'show']);
        Route::post('/create',[OrderController::class,'store']);
    });
});


Route::group(['prefix' => 'merchantfuel'],function () {
    Route::group(['prefix' => 'products'],function () {
        Route::get('/view',[ProductController::class, 'index']);
        Route::get('{product}/show',[ProductController::class, 'show']);
        Route::post('/create',[ProductController::class, 'store']);
        Route::post('/{product}/update',[ProductController::class, 'update']);
        // Route::delete('{product}/delete',[ProductController::class, 'destroy']);
    });

    Route::group(['prefix' => 'partner'],function () {
        Route::post('{partner}/update',[PartnerController::class, 'update']);
    });

    Route::group(['prefix' => 'orderstatus'],function () {
        Route::get('/list',[OrderStatusController::class, 'index']);
    });

});
