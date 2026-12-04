<?php
namespace App\Livewire\Admin;
use App\Models\Servicio;
use Livewire\Component;

class Servicios extends Component
{
    public ?int $editId=null; public string $nombre_servicio='', $descripcion=''; public bool $formulario=false;
    public function mount(): void { abort_unless(auth()->user()->rol?->nombre_rol === 'Administrador',403); }
    public function nuevo(): void { $this->resetForm(); $this->formulario=true; }
    public function editar(int $id): void { $s=Servicio::findOrFail($id); $this->editId=$id; $this->nombre_servicio=$s->nombre_servicio; $this->descripcion=$s->descripcion; $this->formulario=true; }
    public function guardar(): void { $d=$this->validate(['nombre_servicio'=>'required|string|max:100','descripcion'=>'required|string|max:500']); Servicio::updateOrCreate(['id_servicio'=>$this->editId],$d); $this->resetForm(); session()->flash('success','Servicio guardado.'); }
    public function eliminar(int $id): void { $s=Servicio::findOrFail($id); if($s->procedimientos()->exists()){ session()->flash('error','No se puede eliminar: el servicio tiene procedimientos relacionados.'); return; } $s->delete(); session()->flash('success','Servicio eliminado.'); }
    public function cancelar(): void { $this->resetForm(); }
    private function resetForm(): void { $this->reset(['editId','nombre_servicio','descripcion','formulario']); $this->resetValidation(); }
    public function render(){ return view('admin.servicios',['servicios'=>Servicio::withCount('procedimientos')->orderBy('nombre_servicio')->get()])->layout('layouts.app'); }
}
