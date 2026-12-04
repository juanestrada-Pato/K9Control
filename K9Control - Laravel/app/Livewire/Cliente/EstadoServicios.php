<?php
namespace App\Livewire\Cliente;
use App\Models\Procedimiento;
use Livewire\Component;
class EstadoServicios extends Component
{
    public string $filtro='Todos';
    public function mount(): void { abort_unless(auth()->user()->rol?->nombre_rol==='Cliente',403); }
    public function render(){ $q=Procedimiento::with(['mascota','servicio','especialista'])->whereHas('mascota',fn($q)=>$q->where('id_usuarios',auth()->id())); if($this->filtro!=='Todos')$q->where('estado',$this->filtro); return view('cliente.estado-servicios',['procesos'=>$q->latest('fecha_inicio')->get()])->layout('layouts.app'); }
}
