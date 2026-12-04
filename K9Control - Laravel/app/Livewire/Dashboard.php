<?php

namespace App\Livewire;

use App\Models\Mascota;
use App\Models\Procedimiento;
use App\Models\Rol;
use App\Models\Servicio;
use App\Models\Usuario;
use Livewire\Component;

class Dashboard extends Component
{
    public function render()
    {
        $user = auth()->user();
        $role = $user->rol?->nombre_rol;
        $query = Procedimiento::with(['mascota.usuario', 'servicio', 'especialista']);
        if ($role === 'Cliente') $query->whereHas('mascota', fn ($q) => $q->where('id_usuarios', $user->id_usuarios));
        if ($role === 'Especialista') $query->where('id_especialista', $user->id_usuarios);

        return view('dashboard.index', [
            'user' => $user,
            'role' => $role,
            'clientes' => Usuario::whereHas('rol', fn ($q) => $q->where('nombre_rol', 'Cliente'))->count(),
            'mascotas' => $role === 'Cliente' ? $user->mascotas()->count() : Mascota::count(),
            'servicios' => Servicio::count(),
            'procesos' => $query->latest('id_procedimiento')->take(6)->get(),
            'mascotasCliente' => $user->mascotas()->get(),
            'especialistas' => Usuario::whereHas('rol', fn ($q) => $q->where('nombre_rol', 'Especialista'))->count(),
        ])->layout('layouts.app');
    }
}
