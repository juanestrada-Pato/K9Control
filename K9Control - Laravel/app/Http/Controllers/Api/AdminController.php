<?php
namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Support\Crud;
use Illuminate\Http\Request;

class AdminController extends Controller
{
    private function soloAdmin(Request $r): void { abort_unless((int) $r->user()->id_rol === 2, 403); }

    public function index(Request $r, string $entidad)
    {
        $this->soloAdmin($r);
        $id = $r->integer('id') ?: null;
        $campos = array_map(fn ($c) => ['nombre' => $c[0], 'etiqueta' => $c[1], 'tipo' => $c[2],
            'opciones' => collect($c[4] ?? [])->map(fn ($t, $v) => ['valor' => (string) $v, 'texto' => $t])->values()], Crud::campos($entidad, $id));
        return response()->json(['campos' => $campos, 'data' => Crud::listar($entidad)]);
    }
    public function store(Request $r, string $entidad)
    {
        $this->soloAdmin($r); Crud::guardar($entidad, $r->all());
        return response()->json(['message' => 'Registro guardado.'], 201);
    }
    public function update(Request $r, string $entidad, int $id)
    {
        $this->soloAdmin($r); Crud::guardar($entidad, $r->all(), $id);
        return response()->json(['message' => 'Registro actualizado.']);
    }
    public function destroy(Request $r, string $entidad, int $id)
    {
        $this->soloAdmin($r);
        return response()->json(['message' => Crud::borrar($entidad, $id, $r->user()->id_usuarios)]);
    }
}
