<?php

namespace App\Livewire\Auth;

use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Livewire\Component;

class Login extends Component
{
    public string $correo = '';
    public string $password = '';
    public bool $remember = false;

    public function login()
    {
        $data = $this->validate([
            'correo' => ['required', 'email'],
            'password' => ['required', 'string'],
        ], [], ['correo' => 'correo electrónico', 'password' => 'contraseña']);

        $key = Str::transliterate(Str::lower($this->correo).'|'.request()->ip());
        if (RateLimiter::tooManyAttempts($key, 5)) {
            throw ValidationException::withMessages(['correo' => 'Demasiados intentos. Intenta nuevamente en '.RateLimiter::availableIn($key).' segundos.']);
        }

        if (!Auth::attempt(['correo' => $data['correo'], 'password' => $data['password'], 'activo' => 1], $this->remember)) {
            RateLimiter::hit($key, 60);
            throw ValidationException::withMessages(['correo' => 'El correo o la contraseña no son correctos.']);
        }

        RateLimiter::clear($key);
        request()->session()->regenerate();
        return $this->redirectRoute('dashboard');
    }

    public function render() { return view('auth.login')->layout('layouts.public'); }
}
