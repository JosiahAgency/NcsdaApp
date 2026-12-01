<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

Route::prefix('v1')->group(function () {
    Route::get('/home', [\App\Http\Controllers\HomeController::class, 'index']);
    Route::get('/events', [\App\Http\Controllers\ProgramEventController::class, 'index']);
});
