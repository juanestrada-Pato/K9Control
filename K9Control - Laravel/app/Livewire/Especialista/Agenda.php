<?php
namespace App\Livewire\Especialista;
use App\Models\Procedimiento;
use Livewire\Component;
class Agenda extends Component
{
    public function mount(): void { abort_unless(auth()->user()->rol?->nombre_rol==='Especialista',403); }
    public function cambiarEstado(int $id,string $estado): void { abort_unless(in_array($estado,['Pendiente','En Proceso','Realizado','Cancelado'],true),422); $p=Procedimiento::where('id_especialista',auth()->id())->findOrFail($id); $p->estado=$estado; if(in_array($estado,['Realizado','Cancelado']))$p->fecha_fin=now()->toDateString(); $p->save(); session()->flash('success','Estado del servicio actualizado.'); }
    public function render(){ return view('especialista.agenda',['procesos'=>Procedimiento::with(['mascota.usuario','servicio'])->where('id_especialista',auth()->id())->orderBy('fecha_inicio')->orderBy('hora_inicio')->get()])->layout('layouts.app'); }
}
