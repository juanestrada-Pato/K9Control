<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\K9DataController;
use Illuminate\Support\Facades\Route;

Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1');

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/mascotas', [K9DataController::class, 'mascotas']);
    Route::post('/mascotas', [K9DataController::class, 'crearMascota']);
    Route::get('/servicios', [K9DataController::class, 'servicios']);
    Route::get('/procedimientos', [K9DataController::class, 'procedimientos']);
    Route::patch('/procedimientos/{id}', [K9DataController::class, 'actualizarProcedimiento']);
    Route::get('/novedades', [K9DataController::class, 'novedades']);
    Route::get('/hospedajes', [K9DataController::class, 'hospedajes']);
});
