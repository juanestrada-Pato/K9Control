<?php
namespace App\Livewire\Admin;

use App\Support\Crud;
use Livewire\Attributes\Locked;
use Livewire\Component;

class Gestion extends Component
{
    #[Locked] public string $entidad;
    #[Locked] public ?int $editId = null;
    public bool $formulario = false;
    public array $datos = [];
    public string $buscar = '';

    public function boot(): void { abort_unless(auth()->user()?->rol?->nombre_rol === 'Administrador', 403); }
    public function mount(string $entidad): void { abort_unless(isset(Crud::TITULOS[$entidad]), 404); $this->entidad = $entidad; }
    public function nuevo(): void { $this->cancelar(); $this->formulario = true; }
    public function cancelar(): void { $this->reset('editId', 'datos', 'formulario'); $this->resetValidation(); }
    public function editar(int $id): void
    {
        $this->cancelar();
        $fila = collect(Crud::listar($this->entidad))->firstWhere('id', $id);
        abort_unless($fila, 404);
        $this->editId = $id; $this->datos = $fila['valores']; $this->formulario = true;
    }
    public function guardar(): void
    {
        $this->resetValidation();
        Crud::guardar($this->entidad, $this->datos, $this->editId);
        $this->cancelar(); session()->flash('success', 'Registro guardado.');
    }
    public function borrar(int $id): void
    {
        $this->resetValidation();
        session()->flash('success', Crud::borrar($this->entidad, $id, auth()->id()));
    }
    public function render()
    {
        return view('admin.gestion', ['titulo' => Crud::TITULOS[$this->entidad], 'campos' => Crud::campos($this->entidad, $this->editId), 'filas' => Crud::listar($this->entidad, $this->buscar)])->layout('layouts.app');
    }
}
