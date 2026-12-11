<?php
namespace App\Support;

use App\Models\{Hospedaje, Mascota, Novedades, Procedimiento, Servicio, Usuario};
use Illuminate\Support\Facades\{DB, Schema, Validator};
use Illuminate\Validation\{Rule, ValidationException};

/** CRUD del administrador, compartido por la web (Livewire) y la API móvil. */
class Crud
{
    public const TITULOS = ['clientes'=>'Clientes','mascotas'=>'Mascotas','servicios'=>'Servicios','especialistas'=>'Especialistas','administradores'=>'Administradores','citas'=>'Citas','hospedajes'=>'Hospedajes','novedades'=>'Novedades'];
    private const ROLES = ['clientes'=>1,'administradores'=>2,'especialistas'=>3];
    private const MODELOS = ['mascotas'=>Mascota::class,'servicios'=>Servicio::class,'citas'=>Procedimiento::class,'hospedajes'=>Hospedaje::class,'novedades'=>Novedades::class];
    private const ESTADOS = ['Pendiente','En Proceso','Realizado','Cancelado'];

    private static function query(string $e)
    {
        abort_unless(isset(self::TITULOS[$e]), 404);
        return isset(self::ROLES[$e]) ? Usuario::where('id_rol', self::ROLES[$e]) : (self::MODELOS[$e])::query();
    }

    /** Cada campo: [nombre, etiqueta, tipo, reglas, opciones] */
    public static function campos(string $e, $id = null): array
    {
        $personas = fn ($rol) => Usuario::where('id_rol', $rol)->orderBy('nombre')->get()->mapWithKeys(fn ($u) => [$u->id_usuarios => $u->nombreCompleto()])->all();
        $mascota = fn () => ['id_mascota','Mascota','select','required|exists:mascota,id_mascota', Mascota::orderBy('nombre')->pluck('nombre','id_mascota')->all()];
        if (isset(self::ROLES[$e])) return [
            ['nombre','Nombre','text','required|max:100'], ['apellidos','Apellidos','text','required|max:100'],
            ['correo','Correo','email',['required','email','max:50', Rule::unique('usuarios','correo')->ignore($id,'id_usuarios')]],
            ['telefono','Teléfono','number','required|digits_between:7,11'], ['direccion','Dirección','text','required|max:50'],
            ['password','Contraseña (vacía = no cambiar)','password', ($id ? 'nullable' : 'required').'|min:8'],
        ];
        return match ($e) {
            'mascotas' => [['nombre','Nombre','text','required|max:100'], ['raza','Raza','text','required|max:100'], ['edad','Edad','text','required|max:11'], ['precauciones','Precauciones','textarea','nullable|max:300'],
                ['id_usuarios','Dueño','select',['required', Rule::exists('usuarios','id_usuarios')->where('id_rol',1)], $personas(1)]],
            'servicios' => [['nombre_servicio','Nombre','text',['required','max:100', Rule::unique('servicios','nombre_servicio')->ignore($id,'id_servicio')]], ['descripcion','Descripción','textarea','required|max:500']],
            'citas' => [$mascota(), ['id_servicio','Servicio','select','required|exists:servicios,id_servicio', Servicio::orderBy('nombre_servicio')->pluck('nombre_servicio','id_servicio')->all()],
                ['id_especialista','Especialista','select',['nullable', Rule::exists('usuarios','id_usuarios')->where('id_rol',3)], $personas(3)],
                ['fecha_inicio','Fecha inicio (AAAA-MM-DD)','date','required|date_format:Y-m-d'.($id ? '' : '|after_or_equal:today')], ['fecha_fin','Fecha fin','date','required|date_format:Y-m-d|after_or_equal:fecha_inicio'],
                ['hora_inicio','Hora (HH:MM)','time','required|date_format:H:i'],
                ['estado','Estado','select',['required', Rule::in(self::ESTADOS)], array_combine(self::ESTADOS, self::ESTADOS)], ['notas','Notas','textarea','nullable|max:500']],
            'hospedajes' => [$mascota(), ['fecha_inicio','Fecha inicio (AAAA-MM-DD)','date','required|date_format:Y-m-d'], ['fecha_fin','Fecha fin','date','required|date_format:Y-m-d|after_or_equal:fecha_inicio']],
            'novedades' => [$mascota(), ['tipo_novedad','Tipo','text','required|max:100'], ['descripcion','Descripción','textarea','required|max:1000']],
            default => abort(404),
        };
    }

    public static function listar(string $e, string $buscar = ''): array
    {
        $campos = self::campos($e);
        $q = self::query($e);
        return $q->orderByDesc($q->getModel()->getKeyName())->get()->map(function ($m) use ($e, $campos) {
            $valores = []; $texto = [];
            foreach ($campos as $c) {
                if ($c[2] === 'password') continue;
                $v = (string) $m->getRawOriginal($c[0]);
                if ($c[2] === 'date') $v = substr($v, 0, 10);
                if ($c[2] === 'time') $v = substr($v, 0, 5);
                $valores[$c[0]] = $v;
                if ($v !== '') $texto[] = $c[2] === 'select' ? ($c[4][$v] ?? $v) : $v;
            }
            $inactivo = isset(self::ROLES[$e]) && !$m->activo;
            return ['id' => $m->getKey(), 'texto' => ($inactivo ? '[Inactivo] ' : '').implode(' · ', $texto), 'valores' => $valores, 'inactivo' => $inactivo];
        })->filter(fn ($f) => $buscar === '' || mb_stripos($f['texto'], $buscar) !== false)->values()->all();
    }

    public static function guardar(string $e, array $datos, $id = null): void
    {
        $actual = $id ? self::query($e)->findOrFail($id) : null;
        $reglas = []; $nombres = [];
        foreach (self::campos($e, $id) as $c) { $reglas[$c[0]] = $c[3]; $nombres[$c[0]] = $c[1]; }
        $datos = array_map(fn ($v) => $v === '' ? null : $v, $datos);
        $d = Validator::make($datos, $reglas, [], $nombres)->validate();

        if ($e === 'citas' && $d['estado'] !== 'Cancelado') {
            $ocupado = Procedimiento::whereDate('fecha_inicio', $d['fecha_inicio'])->where('hora_inicio', 'like', $d['hora_inicio'].'%')
                ->where('estado', '!=', 'Cancelado')->when($id, fn ($q) => $q->where('id_procedimiento', '!=', $id))
                ->where(fn ($q) => $q->where('id_mascota', $d['id_mascota'])->when($d['id_especialista'] ?? null, fn ($q, $esp) => $q->orWhere('id_especialista', $esp)))->exists();
            if ($ocupado) throw ValidationException::withMessages(['hora_inicio' => 'Ese horario ya está ocupado para la mascota o el especialista.']);
        }
        if ($e === 'hospedajes') {
            $cruce = Hospedaje::where('id_mascota', $d['id_mascota'])->when($id, fn ($q) => $q->where('id_hospedaje', '!=', $id))
                ->whereDate('fecha_inicio', '<=', $d['fecha_fin'])->whereDate('fecha_fin', '>=', $d['fecha_inicio'])->exists();
            if ($cruce) throw ValidationException::withMessages(['fecha_inicio' => 'La mascota ya tiene un hospedaje en esas fechas.']);
        }
        if (isset(self::ROLES[$e])) {
            if (empty($d['password'])) unset($d['password']);
            if (!$id) $d['id_rol'] = self::ROLES[$e];
        }
        if ($e === 'novedades' && !$id) $d['fecha'] = now()->toDateString();
        $actual ? $actual->update($d) : self::query($e)->getModel()->newInstance($d)->save();
    }

    /** Elimina, cancela o activa/desactiva según el módulo. Devuelve el mensaje. */
    public static function borrar(string $e, $id, $yo): string
    {
        $m = self::query($e)->findOrFail($id);
        $error = fn ($t) => throw ValidationException::withMessages(['id' => $t]);
        if ($e === 'novedades') $error('Las novedades solo se registran y modifican.');
        if (isset(self::ROLES[$e])) {
            if ((int) $id === (int) $yo) $error('No puedes desactivar tu propia cuenta.');
            $m->activo = !$m->activo; $m->save();
            if (!$m->activo) {
                $m->tokens()->delete();
                if (Schema::hasTable('sessions')) DB::table('sessions')->where('user_id', $id)->delete();
            }
            return $m->activo ? 'Cuenta activada.' : 'Cuenta desactivada.';
        }
        if ($e === 'citas') { $m->update(['estado' => 'Cancelado']); return 'Cita cancelada.'; }
        if ($e === 'mascotas' && ($m->procedimientos()->exists() || $m->hospedajes()->exists() || $m->novedades()->exists())) $error('La mascota tiene historial y no se puede eliminar.');
        if ($e === 'servicios' && $m->procedimientos()->exists()) $error('El servicio tiene citas relacionadas y no se puede eliminar.');
        $m->delete();
        return 'Registro eliminado.';
    }
}
