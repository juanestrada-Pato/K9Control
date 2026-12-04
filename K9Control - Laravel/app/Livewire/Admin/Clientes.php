<?php
namespace App\Livewire\Admin;
use App\Models\Usuario;
use Livewire\Component;
use Livewire\WithPagination;
class Clientes extends Component
{
    use WithPagination;
    public string $buscar='';
    public function mount(): void { abort_unless(auth()->user()->rol?->nombre_rol === 'Administrador',403); }
    public function render(){ $clientes=Usuario::with('rol')->withCount('mascotas')->whereHas('rol',fn($q)=>$q->where('nombre_rol','Cliente'))->where(fn($q)=>$q->where('nombre','like','%'.$this->buscar.'%')->orWhere('apellidos','like','%'.$this->buscar.'%')->orWhere('correo','like','%'.$this->buscar.'%'))->orderBy('nombre')->paginate(10); return view('admin.clientes',compact('clientes'))->layout('layouts.app'); }
}
