<?php

use App\Http\Controllers\StaffController;
use Illuminate\Support\Facades\Route;

Route::get('/login', [StaffController::class, 'loginForm'])->name('login');
Route::post('/login', [StaffController::class, 'login'])->middleware('throttle:12,1');
Route::middleware('auth')->controller(StaffController::class)->group(function () {
    Route::get('/', 'dashboard')->name('dashboard');
    Route::post('/requests', 'store');
    Route::post('/requests/{bloodRequest}/close', 'close');
    Route::post('/responses/{pledge}/complete', 'complete');
    Route::post('/logout', 'logout');
});
