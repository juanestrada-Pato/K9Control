<?php
namespace App\Livewire\Admin;
use App\Models\Rol;
use App\Models\Usuario;
use Livewire\Component;
use Livewire\WithPagination;
class Especialistas extends Component
{
    use WithPagination;
    public bool $formulario=false; public string $nombre='', $apellidos='', $correo='', $direccion='', $telefono='', $password='';
    public function mount(): void { abort_unless(auth()->user()->rol?->nombre_rol==='Administrador',403); }
    public function nuevo(): void { $this->reset(['nombre','apellidos','correo','direccion','telefono','password']); $this->resetValidation(); $this->formulario=true; }
    public function guardar(): void
    {
        $d=$this->validate(['nombre'=>'required|string|max:100','apellidos'=>'required|string|max:100','correo'=>'required|email|max:50|unique:usuarios,correo','direccion'=>'required|string|max:50','telefono'=>'required|string|max:20','password'=>'required|string|min:8']);
        $rol=Rol::where('nombre_rol','Especialista')->firstOrFail();
        Usuario::create([...$d,'id_rol'=>$rol->id_rol]);
        $this->formulario=false; $this->reset(['nombre','apellidos','correo','direccion','telefono','password']); session()->flash('success','Especialista registrado.');
    }
    public function render(){ return view('admin.especialistas',['especialistas'=>Usuario::whereHas('rol',fn($q)=>$q->where('nombre_rol','Especialista'))->withCount('mascotas')->orderBy('nombre')->paginate(10)])->layout('layouts.app'); }
}
