<?php
namespace App\Livewire\Cliente;
use App\Models\Mascota;
use Livewire\Component;

class Mascotas extends Component
{
    public ?int $editId = null;
    public string $nombre = '', $raza = '', $edad = '', $precauciones = '';
    public bool $formulario = false;
    public function mount(): void { abort_unless(auth()->user()->rol?->nombre_rol === 'Cliente', 403); }
    public function nuevo(): void { $this->resetForm(); $this->formulario = true; }
    public function editar(int $id): void
    {
        $m = auth()->user()->mascotas()->findOrFail($id);
        $this->editId = $id; $this->nombre = $m->nombre; $this->raza = $m->raza; $this->edad = $m->edad; $this->precauciones = $m->precauciones ?? ''; $this->formulario = true;
    }
    public function guardar(): void
    {
        $data = $this->validate(['nombre'=>'required|string|max:100','raza'=>'required|string|max:100','edad'=>'required|string|max:11','precauciones'=>'nullable|string|max:300']);
        auth()->user()->mascotas()->updateOrCreate(['id_mascota'=>$this->editId], $data);
        $this->resetForm(); session()->flash('success','La información de la mascota se guardó correctamente.');
    }
    public function eliminar(int $id): void { $m=auth()->user()->mascotas()->findOrFail($id); if($m->procedimientos()->exists() || $m->hospedajes()->exists() || $m->novedades()->exists()){ session()->flash('error','No se puede eliminar porque la mascota tiene historial relacionado.'); return; } $m->delete(); session()->flash('success','Mascota eliminada.'); }
    public function cancelar(): void { $this->resetForm(); }
    private function resetForm(): void { $this->reset(['editId','nombre','raza','edad','precauciones','formulario']); $this->resetValidation(); }
    public function render() { return view('cliente.mascotas',['mascotas'=>auth()->user()->mascotas()->latest('id_mascota')->get()])->layout('layouts.app'); }
}
