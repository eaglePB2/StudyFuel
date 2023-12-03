<?php

use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Route;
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

Route::get('/dashboard', function () {
    // return view('dashboard');
    return view('index');
})->middleware(['auth', 'verified'])->name('dashboard');

Route::get('/olddashboard', function () {
    return view('dashboard');
})->middleware(['auth', 'verified']);

// Route::group(["as" => 'merchant.', 'middleware' => ['auth']], function(){
//     Route::get("dashboard", [\App\Http\Controllers\Agent\HomeController::class, "index"])->name("home");
//     Route::get('dsr-calculator',[DSRCalculatorController::class, "calculator"])->name("dsr-calculator");
//     Route::post("calculate-dsr", [DSRCalculatorController::class, "calculation"])->name("dsr-calculator.calculate");
//     Route::get("get-file-by-id", [\App\Http\Controllers\FileUploaderController::class, "getFile"])->name('file-get');
//     Route::post("file-upload", [\App\Http\Controllers\FileUploaderController::class, "__invoke"])->name("file-upload");
//     Route::get("cases", [CustomerCaseController::class, "index"])->name("case.list");
//     Route::get("cases/list-type", [CustomerCaseController::class, "indexByStatus"])->name("cases.list-type");
//     Route::get("cases/{case_status}/get", [CustomerCaseController::class, "case_list"])->name("cases.case-status.get");
//     Route::get("case/create",[CustomerCaseController::class, "create"])->name("case.create");
//     Route::get("case/{case}/profile", [CustomerCaseController::class, "profile_scoring"])->name("cases.profile-scoring");
//     Route::get("case/{case}/profile-result", [CustomerCaseController::class, "profile_result"])->name("cases.profile-result");
//     Route::get("case/{case}/edit", [CustomerCaseController::class, "edit"])->name("case.edit");
//     Route::patch("case/{case}", [CustomerCaseController::class, "update"])->name("case.update");
//     Route::get("clients/query", [ClientController::class, "getCustomers"])->name("clients.query");
//     Route::get("client/{customer}/cases", [ClientCaseController::class,"index"])->name("client.cases");
//     Route::resource('clients', "Agent\ClientController");
//     Route::get('profile', [\App\Http\Controllers\Agent\HomeController::class, "profile"])->name("profile");
// });




Route::middleware('auth')->group(function () {
    Route::get('/profile', [ProfileController::class, 'edit'])->name('profile.edit');
    Route::patch('/profile', [ProfileController::class, 'update'])->name('profile.update');
    Route::delete('/profile', [ProfileController::class, 'destroy'])->name('profile.destroy');
});

Route::group(['prefix' => 'template', 'middleware'=>'auth','verified'], function () {
    // Route::get('', [RoutingController::class, 'index'])->name('root');
    Route::get('/home', fn()=>view('index'))->name('home');
    Route::get('{first}/{second}/{third}', [RoutingController::class, 'thirdLevel'])->name('third');
    Route::get('{first}/{second}', [RoutingController::class, 'secondLevel'])->name('second');
    Route::get('{any}', [RoutingController::class, 'root'])->name('any');
});

require __DIR__.'/auth.php';

Route::view('/indexs', 'indexs');
Route::view('/create', 'create');
Route::view('/edit', 'edit');
Route::view('/view', 'view');

// Route::post('/firebase/authenticate-and-insert', [FirebaseController::class, 'authenticateAndInsert']);
