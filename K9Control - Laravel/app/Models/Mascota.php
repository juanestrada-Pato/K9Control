<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Mascota extends Model
{
    protected $table = 'mascota';
    protected $primaryKey = 'id_mascota';
    public $timestamps = false;
    protected $fillable = ['nombre', 'raza', 'edad', 'precauciones', 'id_usuarios'];
    public function usuario() { return $this->belongsTo(Usuario::class, 'id_usuarios', 'id_usuarios'); }
    public function hospedajes() { return $this->hasMany(Hospedaje::class, 'id_mascota', 'id_mascota'); }
    public function novedades() { return $this->hasMany(Novedades::class, 'id_mascota', 'id_mascota'); }
    public function procedimientos() { return $this->hasMany(Procedimiento::class, 'id_mascota', 'id_mascota'); }
}
