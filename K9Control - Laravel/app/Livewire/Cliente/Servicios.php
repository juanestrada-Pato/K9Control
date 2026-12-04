<?php
namespace App\Livewire\Cliente;
use App\Models\Mascota;
use App\Models\Procedimiento;
use App\Models\Servicio;
use Livewire\Component;
class Servicios extends Component
{
    public ?int $id_mascota=null; public ?int $id_servicio=null; public string $fecha_inicio='', $hora_inicio='', $notas='';
    public function mount(): void { abort_unless(auth()->user()->rol?->nombre_rol==='Cliente',403); $this->fecha_inicio=now()->toDateString(); }
    public function agendar(): void
    {
        $d=$this->validate(['id_mascota'=>'required|integer','id_servicio'=>'required|integer','fecha_inicio'=>'required|date|after_or_equal:today','hora_inicio'=>'required|date_format:H:i','notas'=>'nullable|string|max:500']);
        $mascota=auth()->user()->mascotas()->findOrFail($d['id_mascota']); Servicio::findOrFail($d['id_servicio']);
        Procedimiento::create(['fecha_inicio'=>$d['fecha_inicio'],'fecha_fin'=>$d['fecha_inicio'],'hora_inicio'=>$d['hora_inicio'],'estado'=>'Pendiente','id_servicio'=>$d['id_servicio'],'id_mascota'=>$mascota->id_mascota,'notas'=>$d['notas'] ?? null]);
        $this->reset(['id_mascota','id_servicio','hora_inicio','notas']); $this->fecha_inicio=now()->toDateString(); session()->flash('success','Tu solicitud de servicio fue registrada.');
    }
    public function render(){ return view('cliente.servicios',['servicios'=>Servicio::orderBy('nombre_servicio')->get(),'mascotas'=>auth()->user()->mascotas()->orderBy('nombre')->get()])->layout('layouts.app'); }
}
