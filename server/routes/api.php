<?php

use App\Http\Controllers\DonorController;
use Illuminate\Support\Facades\Route;

Route::middleware('throttle:12,1')->group(function () {
    Route::post('login', [DonorController::class, 'login']);
    Route::post('register', [DonorController::class, 'register']);
});
Route::middleware('auth:sanctum')->controller(DonorController::class)->group(function () {
    Route::get('home', 'home');
    Route::put('profile', 'profile');
    Route::post('requests/{bloodRequest}/response', 'respond');
    Route::delete('session', 'logout');
});
