<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Hospedaje;
use App\Models\Mascota;
use App\Models\Novedades;
use App\Models\Procedimiento;
use App\Models\Servicio;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class K9DataController extends Controller
{
    private function esAdmin(Request $request): bool
    {
        return (int) $request->user()->id_rol === 2;
    }

    private function mascotasVisibles(Request $request)
    {
        $query = Mascota::query()->with('usuario:id_usuarios,nombre,apellidos');
        if (!$this->esAdmin($request)) {
            if ((int) $request->user()->id_rol === 1) {
                $query->where('id_usuarios', $request->user()->id_usuarios);
            } else {
                $query->whereHas('procedimientos', function ($q) use ($request) {
                    $q->where('id_especialista', $request->user()->id_usuarios);
                });
            }
        }
        return $query;
    }

    public function mascotas(Request $request)
    {
        return response()->json(['data' => $this->mascotasVisibles($request)->orderBy('nombre')->get()]);
    }

    public function crearMascota(Request $request)
    {
        abort_unless((int) $request->user()->id_rol === 1 || $this->esAdmin($request), 403, 'No tienes permiso para registrar mascotas.');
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

    public function servicios()
    {
        return response()->json(['data' => Servicio::orderBy('nombre_servicio')->get()]);
    }

    public function procedimientos(Request $request)
    {
        $query = Procedimiento::with(['mascota:id_mascota,nombre,raza,id_usuarios', 'servicio:id_servicio,nombre_servicio,descripcion']);
        $rol = (int) $request->user()->id_rol;
        if ($rol === 1) {
            $query->whereHas('mascota', fn ($q) => $q->where('id_usuarios', $request->user()->id_usuarios));
        } elseif ($rol === 3) {
            $query->where('id_especialista', $request->user()->id_usuarios);
        }
        return response()->json(['data' => $query->orderByDesc('fecha_inicio')->get()]);
    }

    public function actualizarProcedimiento(Request $request, int $id)
    {
        abort_unless(in_array((int) $request->user()->id_rol, [2, 3], true), 403);
        $procedimiento = Procedimiento::findOrFail($id);
        if ((int) $request->user()->id_rol === 3 && (int) $procedimiento->id_especialista !== (int) $request->user()->id_usuarios) {
            abort(403, 'Este procedimiento no está asignado a tu usuario.');
        }
        $data = $request->validate([
            'estado' => ['required', Rule::in(['Pendiente', 'En Proceso', 'Realizado', 'Cancelado'])],
            'hora_inicio' => ['nullable', 'date_format:H:i'],
            'hora_fin' => ['nullable', 'date_format:H:i'],
            'notas' => ['nullable', 'string', 'max:500'],
        ]);
        $procedimiento->update($data);
        return response()->json(['message' => 'Procedimiento actualizado.', 'data' => $procedimiento->fresh()->load(['mascota', 'servicio'])]);
    }

    public function novedades(Request $request)
    {
        $query = Novedades::with('mascota:id_mascota,nombre,id_usuarios');
        $rol = (int) $request->user()->id_rol;
        if ($rol === 1) {
            $query->whereHas('mascota', fn ($q) => $q->where('id_usuarios', $request->user()->id_usuarios));
        } elseif ($rol === 3) {
            $query->whereHas('mascota.procedimientos', fn ($q) => $q->where('id_especialista', $request->user()->id_usuarios));
        }
        return response()->json(['data' => $query->orderByDesc('fecha')->get()]);
    }

    public function hospedajes(Request $request)
    {
        $query = Hospedaje::with('mascota:id_mascota,nombre,id_usuarios');
        if ((int) $request->user()->id_rol === 1) {
            $query->whereHas('mascota', fn ($q) => $q->where('id_usuarios', $request->user()->id_usuarios));
        } elseif ((int) $request->user()->id_rol === 3) {
            $query->whereHas('mascota.procedimientos', fn ($q) => $q->where('id_especialista', $request->user()->id_usuarios));
        }
        return response()->json(['data' => $query->orderByDesc('fecha_inicio')->get()]);
    }
}
