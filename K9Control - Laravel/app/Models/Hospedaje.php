<?php

/**
 * Created by Reliese Model.
 */

namespace App\Models;

use Carbon\Carbon;
use Illuminate\Database\Eloquent\Model;

/**
 * Class Hospedaje
 * 
 * @property int $id_hospedaje
 * @property Carbon $fecha_inicio
 * @property Carbon $fecha_fin
 * @property int $id_mascota
 * 
 * @property Mascota $mascota
 *
 * @package App\Models
 */
class Hospedaje extends Model
{
	protected $table = 'hospedaje';
	protected $primaryKey = 'id_hospedaje';
	public $timestamps = false;

	protected $casts = [
		'fecha_inicio' => 'datetime',
		'fecha_fin' => 'datetime',
		'id_mascota' => 'int'
	];

	protected $fillable = [
		'fecha_inicio',
		'fecha_fin',
		'id_mascota'
	];

	public function mascota()
	{
		return $this->belongsTo(Mascota::class, 'id_mascota');
	}
}
