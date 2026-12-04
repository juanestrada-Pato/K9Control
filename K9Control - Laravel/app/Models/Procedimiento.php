<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Procedimiento extends Model
{
    protected $table = 'procedimientos';
    protected $primaryKey = 'id_procedimiento';
    public $timestamps = false;
    protected $fillable = ['fecha_inicio', 'fecha_fin', 'hora_inicio', 'hora_fin', 'estado', 'id_servicio', 'id_mascota', 'id_especialista', 'notas'];
    protected function casts(): array { return ['fecha_inicio' => 'date', 'fecha_fin' => 'date']; }
    public function mascota() { return $this->belongsTo(Mascota::class, 'id_mascota', 'id_mascota'); }
    public function servicio() { return $this->belongsTo(Servicio::class, 'id_servicio', 'id_servicio'); }
    public function especialista() { return $this->belongsTo(Usuario::class, 'id_especialista', 'id_usuarios'); }
}
