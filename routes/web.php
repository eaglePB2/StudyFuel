<?php

use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\PartnerController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\RoutingController;
use App\Http\Controllers\FirebaseController;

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

Route::get('/', function () {
    return view('welcome');
})->middleware(['auth', 'verified'])->name('welcome');

Route::middleware(['auth', 'verified'])->group(function () {

    //Dashboard
    Route::get('/dashboard', function () {
        // return view('dashboard'); later need to write an Dashboard Controller
        return view('index');
    })->name('dashboard');

    //Profile
    Route::get('/profile', [ProfileController::class, 'edit'])->name('profile.edit');
    Route::patch('/profile', [ProfileController::class, 'update'])->name('profile.update');
    Route::delete('/profile', [ProfileController::class, 'destroy'])->name('profile.destroy');

    //Partner
    Route::get('/partner', [PartnerController::class, 'index'])->name('partner.index');
    // Route::get('/partner/create', [PartnerController::class, 'create'])->name('partner.create');
    Route::post('/partner', [PartnerController::class, 'store'])->name('partner.store');
    Route::get('/partner/{partner}', [PartnerController::class, 'show'])->name('partner.show');
    // Route::get('/partner/{partner}/edit', [PartnerController::class, 'edit'])->name('partner.edit');
    Route::patch('/partner/{partner}', [PartnerController::class, 'update'])->name('partner.update');
    Route::delete('/partner/{partner}', [PartnerController::class, 'destroy'])->name('partner.destroy');
});


//For Temporary Routing Use
Route::group(['prefix' => 'template', 'middleware'=>'auth','verified'], function () {
    // Route::get('', [RoutingController::class, 'index'])->name('root');
    Route::get('/home', fn()=>view('index'))->name('home');
    Route::get('{first}/{second}/{third}', [RoutingController::class, 'thirdLevel'])->name('third');
    Route::get('{first}/{second}', [RoutingController::class, 'secondLevel'])->name('second');
    Route::get('{any}', [RoutingController::class, 'root'])->name('any');
});

require __DIR__.'/auth.php';

// Route::post('/firebase/authenticate-and-insert', [FirebaseController::class, 'authenticateAndInsert']);
