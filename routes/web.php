<?php

use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AdminController;
use App\Http\Controllers\OrderController;
use App\Http\Controllers\MemberController;
use App\Http\Controllers\MethodController;
use App\Http\Controllers\PartnerController;
use App\Http\Controllers\ProductController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\RoutingController;
use App\Http\Controllers\FirebaseController;
use App\Http\Controllers\DashboardController;

/*
|--------------------------------------------------------------------------
| Web Routes
|--------------------------------------------------------------------------
|
| Here is where you can register web routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "web" middleware group. Make something great!
|
*/

// Route::get('/', function () {
//     return view('welcome');
// })->middleware(['auth', 'verified'])->name('welcome');

Route::middleware(['auth', 'verified'])->group(function () {

    //Profile
    Route::group(['prefix' => 'profile'], function () {
        Route::get('/', [ProfileController::class, 'index'])->name('profile.index');
        Route::patch('/updateprofile', [ProfileController::class, 'updateProfile'])->name('profile.updateprofile');
        Route::put('/updatepassword', [ProfileController::class, 'updatePassword'])->name('profile.updatepassword');
    });

    Route::middleware('force.password.change')->group(function () {
        //Dashboard
        Route::get('/', [DashboardController::class, 'index'])->name('dashboard');
        Route::group(['prefix' => 'dashboard'], function () {
            Route::get('/chart-data-weekly', [DashboardController::class, 'getWeeklyChartData'])->name('dashboard.weeklyChartData');
            Route::get('/chart-data-monthly', [DashboardController::class, 'getMonthlyChartData'])->name('dashboard.monthlyChartData');
            Route::get('/chart-data-yearly', [DashboardController::class, 'getYearlyChartData'])->name('dashboard.yearlyChartData');
        });

        //Partner
        Route::group(['prefix' => 'partners'], function () {
            Route::get('/', [PartnerController::class, 'index'])->name('partner.index');
            Route::get('/trashed', [PartnerController::class, 'showTrash'])->name('partner.trashed');
            Route::get('/{partner}/restore', [PartnerController::class, 'restoreTrash'])->name('partner.restore')->middleware('superadmin');
            Route::get('/{partner}', [PartnerController::class, 'show'])->name('partner.show');
            // Route::get('/{partner}/edit', [PartnerController::class, 'edit'])->name('partner.edit');
            // Route::get('/create', [PartnerController::class, 'create'])->name('partner.create');
            Route::post('/{partner}/resetpassword', [PartnerController::class, 'resetpassword'])->name('partner.reset');
            Route::post('/store', [PartnerController::class, 'store'])->name('partner.store');
            Route::post('/{partner}/update', [PartnerController::class, 'update'])->name('partner.update');
            Route::delete('/{partner}', [PartnerController::class, 'destroy'])->name('partner.destroy');
        });

        //Admin
        Route::group(['prefix' => 'admin', 'middleware' => ['superadmin']], function () {
            Route::get('/', [AdminController::class, 'index'])->name('admin.index');
            Route::get('/trashed', [AdminController::class, 'showTrash'])->name('admin.trashed');
            Route::get('/{admin}/restore', [AdminController::class, 'restoreTrash'])->name('admin.restore');
            Route::get('/{admin}', [AdminController::class, 'show'])->name('admin.show');
            // Route::get('/{admin}/edit', [AdminController::class, 'edit'])->name('admin.edit');
            // Route::get('/create', [AdminController::class, 'create'])->name('admin.create');
            Route::post('/{admin}/resetpassword', [AdminController::class, 'resetpassword'])->name('admin.reset');
            Route::post('/store', [AdminController::class, 'store'])->name('admin.store');
            // Route::post('admin/{admin}', 'AdminController@update')->name('admin.update');
            Route::post('/{admin}/update', [AdminController::class, 'update'])->name('admin.update');
            Route::delete('/{admin}', [AdminController::class, 'destroy'])->name('admin.destroy');
        });

        // Product
        Route::group(['prefix' => 'product'], function () {
            Route::get('/', [ProductController::class, 'index'])->name('product.index');
            Route::get('/trashed', [ProductController::class, 'showTrash'])->name('product.trashed');
            Route::get('/{product}', [ProductController::class, 'show'])->name('product.show');
            Route::get('/{product}/restore', [ProductController::class, 'restoreTrash'])->name('product.restore');
            // Route::get('/create', [ProductController::class, 'create'])->name('product.create');
            Route::post('/store', [ProductController::class, 'store'])->name('product.store');
            // Route::get('/{product}/edit', [ProductController::class, 'edit'])->name('product.edit');
            Route::post('/{product}/update', [ProductController::class, 'update'])->name('product.update');
            Route::delete('/{product}', [ProductController::class, 'destroy'])->name('product.destroy');
        });

        // Payment=Method
        Route::group(['prefix' => 'method', 'middleware' => ['superadmin']], function () {
            Route::get('/', [MethodController::class, 'index'])->name('method.index');
            Route::get('/{method}/restore', [MethodController::class, 'restoreTrash'])->name('method.restore');
            Route::delete('/{method}', [MethodController::class, 'destroy'])->name('method.destroy');
        });

        // Members Route
        Route::group(['prefix' => 'members'], function () {
            Route::get('/', [MemberController::class, 'index'])->name('member.index');
            Route::get('/{member}/restore', [MemberController::class, 'restoreTrash'])->name('member.restore');
            Route::delete('/{member}', [MemberController::class, 'destroy'])->name('member.destroy');
        });

        //Order Route
        Route::group(['prefix' => 'order'], function () {
            Route::get('/', [OrderController::class, 'index'])->name('order.index');
            Route::get('/{order}', [OrderController::class, 'show'])->name('order.show');
        });
    });
});


//For Temporary Routing Use
Route::group(['prefix' => 'template', 'middleware' => 'auth', 'verified'], function () {
    // Route::get('', [RoutingController::class, 'index'])->name('root');
    Route::get('/home', fn () => view('index'))->name('home');
    Route::get('{first}/{second}/{third}', [RoutingController::class, 'thirdLevel'])->name('third');
    Route::get('{first}/{second}', [RoutingController::class, 'secondLevel'])->name('second');
    Route::get('{any}', [RoutingController::class, 'root'])->name('any');
});

require __DIR__ . '/auth.php';
