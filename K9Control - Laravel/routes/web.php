<?php

use Illuminate\Support\Facades\Route;
use App\Livewire\Auth\Login;
use App\Livewire\Auth\Register;
use App\Livewire\Dashboard;
use App\Livewire\Admin\Clientes as AdminClientes;
use App\Livewire\Admin\Servicios as AdminServicios;
use App\Livewire\Admin\Procesos as AdminProcesos;
use App\Livewire\Admin\Especialistas as AdminEspecialistas;
use App\Livewire\Admin\Reportes as AdminReportes;
use App\Livewire\Cliente\Mascotas;
use App\Livewire\Cliente\Servicios as ClienteServicios;
use App\Livewire\Cliente\EstadoServicios;
use App\Livewire\Especialista\Agenda;

use App\Models\Servicio;

Route::get('/', function () {
    $servicios = Servicio::orderBy('nombre_servicio')->get();

    return view('inicio', compact('servicios'));
})->name('home');
Route::middleware('guest')->group(function () {
    Route::get('/login', Login::class)->name('login');
    Route::get('/registro', Register::class)->name('register');
});
Route::middleware('auth')->group(function () {
    Route::get('/dashboard', Dashboard::class)->name('dashboard');
    Route::get('/mis-mascotas', Mascotas::class)->name('cliente.mascotas');
    Route::get('/servicios', ClienteServicios::class)->name('cliente.servicios');
    Route::get('/estado-servicios', EstadoServicios::class)->name('cliente.estado');
    Route::redirect('/admin/clientes', '/admin/gestion/clientes')->name('admin.clientes');
    Route::redirect('/admin/servicios', '/admin/gestion/servicios')->name('admin.servicios');
    Route::get('/admin/gestion/{entidad}', \App\Livewire\Admin\Gestion::class)->name('admin.gestion');
    Route::get('/admin/procesos', AdminProcesos::class)->name('admin.procesos');
    Route::redirect('/admin/especialistas', '/admin/gestion/especialistas')->name('admin.especialistas');
    Route::get('/admin/reportes', AdminReportes::class)->name('admin.reportes');
    Route::get('/especialista/agenda', Agenda::class)->name('especialista.agenda');
    Route::post('/logout', function () {
        auth()->logout();
        request()->session()->invalidate();
        request()->session()->regenerateToken();
        return redirect()->route('home');
    })->name('logout');
});
