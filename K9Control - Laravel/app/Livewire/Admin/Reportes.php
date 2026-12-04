<?php
namespace App\Livewire\Admin;
use App\Models\Procedimiento;
use App\Models\Servicio;
use App\Models\Usuario;
use App\Models\Mascota;
use Livewire\Component;
class Reportes extends Component
{
    public function mount(): void { abort_unless(auth()->user()->rol?->nombre_rol==='Administrador',403); }
    public function render(){ return view('admin.reportes',['clientes'=>Usuario::whereHas('rol',fn($q)=>$q->where('nombre_rol','Cliente'))->count(),'mascotas'=>Mascota::count(),'servicios'=>Servicio::count(),'estados'=>Procedimiento::selectRaw('estado, COUNT(*) as total')->groupBy('estado')->pluck('total','estado'),'porServicio'=>Servicio::withCount('procedimientos')->get()])->layout('layouts.app'); }
}
