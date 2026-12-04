<?php

namespace App\Livewire\Auth;

use App\Models\Rol;
use App\Models\Usuario;
use Illuminate\Support\Facades\Auth;
use Livewire\Component;

class Register extends Component
{
    public string $nombre = '';
    public string $apellidos = '';
    public string $correo = '';
    public string $direccion = '';
    public string $telefono = '';
    public string $password = '';
    public string $password_confirmation = '';

    public function register()
    {
        $data = $this->validate([
            'nombre' => ['required', 'string', 'max:100'],
            'apellidos' => ['required', 'string', 'max:100'],
            'correo' => ['required', 'email', 'max:50', 'unique:usuarios,correo'],
            'direccion' => ['required', 'string', 'max:50'],
            'telefono' => ['required', 'string', 'max:20'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ]);

        $rol = Rol::where('nombre_rol', 'Cliente')->first();
        if (!$rol) {
            $this->addError('correo', 'No se encontró el rol Cliente en la base de datos.');
            return;
        }

        $usuario = Usuario::create([
            'nombre' => $data['nombre'], 'apellidos' => $data['apellidos'],
            'correo' => strtolower($data['correo']), 'direccion' => $data['direccion'],
            'telefono' => $data['telefono'], 'id_rol' => $rol->id_rol,
            'password' => $data['password'],
        ]);

        Auth::login($usuario);
        request()->session()->regenerate();
        return $this->redirectRoute('dashboard');
    }

    public function render() { return view('auth.register')->layout('layouts.public'); }
}
