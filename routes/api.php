<?php

use App\Models\Partner;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\PartnerController;
use App\Http\Controllers\Api\ProductController;
use App\Http\Controllers\API\OrderController;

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
    });
    Route::group(['prefix' => 'partner'],function () {
        Route::get('/view',[PartnerController::class, 'index']);
    });

    Route::group(['prefix'=>'order'],function (){
        Route::post('/create',[OrderController::class,'store']);
        Route::post('{id}/show',[OrderController::class,'show']);
        Route::post('/index',[OrderController::class,'index']);
    });
});


Route::group(['prefix' => 'merchantfuel'],function () {
    Route::group(['prefix' => 'products'],function () {
        Route::get('/view/{id}',[ProductController::class,'show']);
        Route::post('create',[ProductController::class,'store']);
        Route::put('update/{id}',[ProductController::class,'update']);
        Route::delete('delete/{id}',[ProductController::class,'destroy']);
    });

    Route::group(['prefix' => 'partner'],function () {
        Route::get('/view/{id}',[PartnerController::class,'show']);
        Route::post('create',[PartnerController::class,'store']);
        Route::put('update/{id}',[PartnerController::class,'update']);
        Route::delete('delete/{id}',[PartnerController::class,'destroy']);
    });

});
