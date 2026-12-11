<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Usuario;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $data = $request->validate([
            'correo' => ['required', 'email'],
            'password' => ['required', 'string'],
            'nombre_dispositivo' => ['nullable', 'string', 'max:100'],
        ]);

        $usuario = Usuario::with('rol')->where('correo', $data['correo'])->first();

        if (!$usuario || !$usuario->password || !Hash::check($data['password'], $usuario->password) || !($usuario->activo ?? true)) {
            throw ValidationException::withMessages([
                'correo' => ['Las credenciales ingresadas no son correctas.'],
            ]);
        }

        $token = $usuario->createToken($data['nombre_dispositivo'] ?? 'K9 Control Flutter')->plainTextToken;

        return response()->json([
            'message' => 'Inicio de sesión correcto.',
            'token' => $token,
            'usuario' => $this->usuarioResource($usuario),
        ]);
    }

    public function me(Request $request)
    {
        return response()->json(['usuario' => $this->usuarioResource($request->user()->load('rol'))]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()?->delete();
        return response()->json(['message' => 'Sesión cerrada correctamente.']);
    }

    private function usuarioResource(Usuario $usuario): array
    {
        return [
            'id_usuarios' => $usuario->id_usuarios,
            'nombre' => $usuario->nombre,
            'apellidos' => $usuario->apellidos,
            'nombre_completo' => $usuario->nombreCompleto(),
            'correo' => $usuario->correo,
            'direccion' => $usuario->direccion,
            'telefono' => $usuario->telefono,
            'id_rol' => $usuario->id_rol,
            'rol' => $usuario->rol?->nombre_rol,
        ];
    }
}
