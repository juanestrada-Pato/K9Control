<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Hospedaje;
use App\Models\Mascota;
use App\Models\Novedades;
use App\Models\Procedimiento;
use App\Models\Servicio;
use App\Models\Usuario;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Validation\Rule;

class K9DataController extends Controller
{
    private const CLIENTE = 1;
    private const ADMIN = 2;
    private const ESPECIALISTA = 3;

    private function rol(Request $request): int
    {
        return (int) $request->user()->id_rol;
    }

    private function esAdmin(Request $request): bool
    {
        return $this->rol($request) === self::ADMIN;
    }

    private function mascotasVisibles(Request $request)
    {
        $query = Mascota::query()
            ->with('usuario:id_usuarios,nombre,apellidos')
            ->withCount([
                'procedimientos as procedimientos_activos' => fn ($q) => $q->whereIn('estado', ['Pendiente', 'En Proceso']),
                'procedimientos as procedimientos_en_proceso' => fn ($q) => $q->where('estado', 'En Proceso'),
            ]);

        if ($this->rol($request) === self::CLIENTE) {
            $query->where('id_usuarios', $request->user()->id_usuarios);
        } elseif ($this->rol($request) === self::ESPECIALISTA) {
            $query->whereHas('procedimientos', fn ($q) => $q->where('id_especialista', $request->user()->id_usuarios));
        }

        return $query;
    }

    // ---------------------------------------------------------------- Mascotas

    public function mascotas(Request $request)
    {
        return response()->json(['data' => $this->mascotasVisibles($request)->orderBy('nombre')->get()]);
    }

    public function crearMascota(Request $request)
    {
        abort_unless($this->rol($request) === self::CLIENTE || $this->esAdmin($request), 403, 'No tienes permiso para registrar mascotas.');
        $data = $request->validate([
            'nombre' => ['required', 'string', 'max:100'],
            'raza' => ['required', 'string', 'max:100'],
            'edad' => ['required', 'string', 'max:11'],
            'precauciones' => ['nullable', 'string', 'max:300'],
            'id_usuarios' => ['prohibited'],
        ]);
        $data['id_usuarios'] = $request->user()->id_usuarios;
        $mascota = Mascota::create($data);
        return response()->json(['message' => 'Mascota registrada.', 'data' => $mascota], 201);
    }

    public function actualizarMascota(Request $request, int $id)
    {
        $mascota = Mascota::findOrFail($id);
        $esDuenio = $this->rol($request) === self::CLIENTE && (int) $mascota->id_usuarios === (int) $request->user()->id_usuarios;
        abort_unless($esDuenio || $this->esAdmin($request), 403, 'No tienes permiso para editar esta mascota.');

        $data = $request->validate([
            'nombre' => ['required', 'string', 'max:100'],
            'raza' => ['required', 'string', 'max:100'],
            'edad' => ['required', 'string', 'max:11'],
            'precauciones' => ['nullable', 'string', 'max:300'],
            'id_usuarios' => ['prohibited'],
        ]);
        $mascota->update($data);
        return response()->json(['message' => 'Mascota actualizada.', 'data' => $mascota->fresh()]);
    }

    // ---------------------------------------------------------------- Servicios

    public function servicios()
    {
        return response()->json(['data' => Servicio::orderBy('nombre_servicio')->get()]);
    }

    // ---------------------------------------------------------------- Procedimientos

    private function procedimientosQuery(Request $request)
    {
        $query = Procedimiento::with([
            'mascota:id_mascota,nombre,raza,edad,precauciones,id_usuarios',
            'mascota.usuario:id_usuarios,nombre,apellidos',
            'servicio:id_servicio,nombre_servicio,descripcion',
            'especialista:id_usuarios,nombre,apellidos',
        ]);
        $rol = $this->rol($request);
        if ($rol === self::CLIENTE) {
            $query->whereHas('mascota', fn ($q) => $q->where('id_usuarios', $request->user()->id_usuarios));
        } elseif ($rol === self::ESPECIALISTA) {
            $query->where('id_especialista', $request->user()->id_usuarios);
        }
        return $query;
    }

    public function procedimientos(Request $request)
    {
        return response()->json([
            'data' => $this->procedimientosQuery($request)->orderByDesc('fecha_inicio')->orderBy('hora_inicio')->get(),
        ]);
    }

    public function crearProcedimiento(Request $request)
    {
        $rol = $this->rol($request);
        abort_unless(in_array($rol, [self::CLIENTE, self::ADMIN], true), 403, 'No tienes permiso para agendar servicios.');

        $data = $request->validate([
            'id_servicio' => ['required', 'integer', Rule::exists('servicios', 'id_servicio')],
            'id_mascota' => ['required', 'integer', Rule::exists('mascota', 'id_mascota')],
            'fecha_inicio' => ['required', 'date', 'after_or_equal:today'],
            'fecha_fin' => ['nullable', 'date', 'after_or_equal:fecha_inicio'],
            'hora_inicio' => ['nullable', 'date_format:H:i'],
            'notas' => ['nullable', 'string', 'max:500'],
        ]);

        if ($rol === self::CLIENTE) {
            $esSuya = Mascota::where('id_mascota', $data['id_mascota'])
                ->where('id_usuarios', $request->user()->id_usuarios)
                ->exists();
            abort_unless($esSuya, 403, 'Esa mascota no está registrada en tu cuenta.');
        }

        $data['fecha_fin'] = $data['fecha_fin'] ?? $data['fecha_inicio'];
        $data['estado'] = 'Pendiente';

        $procedimiento = Procedimiento::create($data);

        return response()->json([
            'message' => 'Servicio agendado.',
            'data' => $this->procedimientosQuery($request)->findOrFail($procedimiento->id_procedimiento),
        ], 201);
    }

    public function actualizarProcedimiento(Request $request, int $id)
    {
        abort_unless(in_array($this->rol($request), [self::ADMIN, self::ESPECIALISTA], true), 403);
        $procedimiento = Procedimiento::findOrFail($id);
        if ($this->rol($request) === self::ESPECIALISTA && (int) $procedimiento->id_especialista !== (int) $request->user()->id_usuarios) {
            abort(403, 'Este procedimiento no está asignado a tu usuario.');
        }

        $rules = [
            'estado' => ['sometimes', 'required', Rule::in(['Pendiente', 'En Proceso', 'Realizado', 'Cancelado'])],
            'hora_inicio' => ['nullable', 'date_format:H:i'],
            'hora_fin' => ['nullable', 'date_format:H:i'],
            'notas' => ['nullable', 'string', 'max:500'],
        ];
        if ($this->esAdmin($request)) {
            $rules['id_especialista'] = ['nullable', 'integer', Rule::exists('usuarios', 'id_usuarios')->where('id_rol', self::ESPECIALISTA)];
        }

        $procedimiento->update($request->validate($rules));

        return response()->json([
            'message' => 'Procedimiento actualizado.',
            'data' => $this->procedimientosQuery($request)->findOrFail($id),
        ]);
    }

    // ---------------------------------------------------------------- Novedades

    public function novedades(Request $request)
    {
        $query = Novedades::with('mascota:id_mascota,nombre,id_usuarios');
        $rol = $this->rol($request);
        if ($rol === self::CLIENTE) {
            $query->whereHas('mascota', fn ($q) => $q->where('id_usuarios', $request->user()->id_usuarios));
        } elseif ($rol === self::ESPECIALISTA) {
            $query->whereHas('mascota.procedimientos', fn ($q) => $q->where('id_especialista', $request->user()->id_usuarios));
        }
        return response()->json(['data' => $query->orderByDesc('fecha')->orderByDesc('id_novedad')->get()]);
    }

    public function crearNovedad(Request $request)
    {
        abort_unless(in_array($this->rol($request), [self::ADMIN, self::ESPECIALISTA], true), 403, 'No tienes permiso para registrar novedades.');

        $data = $request->validate([
            'tipo_novedad' => ['required', 'string', 'max:100'],
            'descripcion' => ['required', 'string', 'max:1000'],
            'id_mascota' => ['required', 'integer', Rule::exists('mascota', 'id_mascota')],
        ]);

        if ($this->rol($request) === self::ESPECIALISTA) {
            $asignada = $this->mascotasVisibles($request)->where('id_mascota', $data['id_mascota'])->exists();
            abort_unless($asignada, 403, 'Esa mascota no está asignada a tu usuario.');
        }

        $data['fecha'] = Carbon::today()->toDateString();
        $novedad = Novedades::create($data);

        return response()->json(['message' => 'Novedad registrada.', 'data' => $novedad->load('mascota:id_mascota,nombre,id_usuarios')], 201);
    }

    // ---------------------------------------------------------------- Hospedajes

    public function hospedajes(Request $request)
    {
        $query = Hospedaje::with('mascota:id_mascota,nombre,id_usuarios');
        if ($this->rol($request) === self::CLIENTE) {
            $query->whereHas('mascota', fn ($q) => $q->where('id_usuarios', $request->user()->id_usuarios));
        } elseif ($this->rol($request) === self::ESPECIALISTA) {
            $query->whereHas('mascota.procedimientos', fn ($q) => $q->where('id_especialista', $request->user()->id_usuarios));
        }
        return response()->json(['data' => $query->orderByDesc('fecha_inicio')->get()]);
    }

    // ---------------------------------------------------------------- Administración

    public function usuarios(Request $request)
    {
        abort_unless($this->esAdmin($request), 403);
        $rol = (int) $request->query('rol', self::CLIENTE);

        $query = Usuario::query()
            ->select(['id_usuarios', 'nombre', 'apellidos', 'correo', 'telefono', 'direccion', 'id_rol'])
            ->where('id_rol', $rol)
            ->orderBy('nombre');
        if ($rol === self::CLIENTE) {
            $query->withCount('mascotas');
        }

        return response()->json(['data' => $query->get()]);
    }

    public function resumen(Request $request)
    {
        abort_unless($this->esAdmin($request), 403);
        $hoy = Carbon::today()->toDateString();

        $deHoy = fn () => Procedimiento::whereDate('fecha_inicio', '<=', $hoy)
            ->whereDate('fecha_fin', '>=', $hoy)
            ->where('estado', '!=', 'Cancelado');

        return response()->json([
            'fecha' => $hoy,
            'clientes' => Usuario::where('id_rol', self::CLIENTE)->count(),
            'especialistas' => Usuario::where('id_rol', self::ESPECIALISTA)->count(),
            'mascotas' => Mascota::count(),
            'servicios_catalogo' => Servicio::count(),
            'servicios_hoy' => $deHoy()->count(),
            'en_proceso' => Procedimiento::where('estado', 'En Proceso')->count(),
            'pendientes' => Procedimiento::where('estado', 'Pendiente')->count(),
        ]);
    }

    public function reportes(Request $request)
    {
        abort_unless($this->esAdmin($request), 403);
        $fin = Carbon::today();
        $inicio = $fin->copy()->subDays(6);

        $semana = Procedimiento::whereDate('fecha_inicio', '<=', $fin->toDateString())
            ->whereDate('fecha_fin', '>=', $inicio->toDateString())
            ->get(['fecha_inicio', 'fecha_fin', 'estado']);

        $dias = [];
        for ($i = 0; $i < 7; $i++) {
            $dia = $inicio->copy()->addDays($i)->toDateString();
            $dias[] = [
                'fecha' => $dia,
                'total' => $semana->filter(fn ($p) => $p->estado !== 'Cancelado'
                    && $p->fecha_inicio->toDateString() <= $dia
                    && $p->fecha_fin->toDateString() >= $dia)->count(),
            ];
        }

        $total = $semana->count();
        $realizados = $semana->where('estado', 'Realizado')->count();

        $top = Servicio::withCount('procedimientos')
            ->orderByDesc('procedimientos_count')
            ->get()
            ->map(fn ($s) => ['nombre_servicio' => $s->nombre_servicio, 'total' => $s->procedimientos_count])
            ->values();

        return response()->json([
            'desde' => $inicio->toDateString(),
            'hasta' => $fin->toDateString(),
            'total_servicios' => $total,
            'realizados' => $realizados,
            'porcentaje_realizados' => $total > 0 ? (int) round($realizados * 100 / $total) : 0,
            'por_dia' => $dias,
            'servicios_mas_solicitados' => $top,
        ]);
    }
}
