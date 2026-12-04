<?php

/**
 * Created by Reliese Model.
 */

namespace App\Models;

use Carbon\Carbon;
use Illuminate\Database\Eloquent\Model;

/**
 * Class Novedade
 * 
 * @property int $id_novedad
 * @property string $tipo_novedad
 * @property string $descripcion
 * @property Carbon $fecha
 * @property int $id_mascota
 * 
 * @property Mascota $mascota
 *
 * @package App\Models
 */
class Novedades extends Model
{
	protected $table = 'novedades';
	protected $primaryKey = 'id_novedad';
	public $timestamps = false;

	protected $casts = [
		'fecha' => 'datetime',
		'id_mascota' => 'int'
	];

	protected $fillable = [
		'tipo_novedad',
		'descripcion',
		'fecha',
		'id_mascota'
	];

	public function mascota()
	{
		return $this->belongsTo(Mascota::class, 'id_mascota');
	}
}
