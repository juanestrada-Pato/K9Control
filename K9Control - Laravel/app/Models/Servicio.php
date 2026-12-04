<?php

/**
 * Created by Reliese Model.
 */

namespace App\Models;

use Illuminate\Database\Eloquent\Collection;
use Illuminate\Database\Eloquent\Model;

/**
 * Class Servicio
 * 
 * @property int $id_servicio
 * @property string $nombre_servicio
 * @property string $descripcion
 * 
 * @property Collection|Procedimiento[] $procedimientos
 *
 * @package App\Models
 */
class Servicio extends Model
{
	protected $table = 'servicios';
	protected $primaryKey = 'id_servicio';
	public $timestamps = false;

	protected $fillable = [
		'nombre_servicio',
		'descripcion'
	];

	public function procedimientos()
	{
		return $this->hasMany(Procedimiento::class, 'id_servicio');
	}
}
