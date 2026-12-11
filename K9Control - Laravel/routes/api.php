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
    Route::put('/mascotas/{id}', [K9DataController::class, 'actualizarMascota']);
    Route::get('/servicios', [K9DataController::class, 'servicios']);
    Route::get('/procedimientos', [K9DataController::class, 'procedimientos']);
    Route::post('/procedimientos', [K9DataController::class, 'crearProcedimiento']);
    Route::patch('/procedimientos/{id}', [K9DataController::class, 'actualizarProcedimiento']);
    Route::get('/novedades', [K9DataController::class, 'novedades']);
    Route::post('/novedades', [K9DataController::class, 'crearNovedad']);
    Route::get('/hospedajes', [K9DataController::class, 'hospedajes']);

    Route::get('/admin/{entidad}', [\App\Http\Controllers\Api\AdminController::class, 'index']);
    Route::post('/admin/{entidad}', [\App\Http\Controllers\Api\AdminController::class, 'store']);
    Route::put('/admin/{entidad}/{id}', [\App\Http\Controllers\Api\AdminController::class, 'update']);
    Route::delete('/admin/{entidad}/{id}', [\App\Http\Controllers\Api\AdminController::class, 'destroy']);

    // Solo administrador
    Route::get('/usuarios', [K9DataController::class, 'usuarios']);
    Route::get('/resumen', [K9DataController::class, 'resumen']);
    Route::get('/reportes', [K9DataController::class, 'reportes']);
});
