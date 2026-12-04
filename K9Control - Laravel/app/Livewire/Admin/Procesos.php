<?php
namespace App\Livewire\Admin;
use App\Models\Procedimiento;
use App\Models\Usuario;
use Livewire\Component;
use Livewire\WithPagination;
class Procesos extends Component
{
    use WithPagination;
    public string $filtro='Todos';
    public function mount(): void { abort_unless(auth()->user()->rol?->nombre_rol === 'Administrador',403); }
    public function cambiarEstado(int $id,string $estado): void { abort_unless(in_array($estado,['Pendiente','En Proceso','Realizado','Cancelado'],true),422); $p=Procedimiento::findOrFail($id); $p->estado=$estado; $p->save(); if(in_array($estado,['Realizado','Cancelado'])) $p->fecha_fin=now()->toDateString(); $p->save(); session()->flash('success','Estado actualizado.'); }
    public function asignar(int $id, $especialista): void { $p=Procedimiento::findOrFail($id); $especialista = ($especialista === null || $especialista === '') ? null : (int) $especialista; if($especialista && !Usuario::where('id_usuarios',$especialista)->whereHas('rol',fn($q)=>$q->where('nombre_rol','Especialista'))->exists()) abort(422); $p->id_especialista=$especialista; $p->save(); session()->flash('success','Especialista asignado.'); }
    public function render(){ $q=Procedimiento::with(['mascota.usuario','servicio','especialista'])->latest('fecha_inicio'); if($this->filtro!=='Todos')$q->where('estado',$this->filtro); return view('admin.procesos',['procesos'=>$q->paginate(12),'especialistas'=>Usuario::whereHas('rol',fn($q)=>$q->where('nombre_rol','Especialista'))->orderBy('nombre')->get()])->layout('layouts.app'); }
}
