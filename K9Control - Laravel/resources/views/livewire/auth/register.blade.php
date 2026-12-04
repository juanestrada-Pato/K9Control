<?php

use App\Models\User;
use Illuminate\Auth\Events\Registered;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rules;
use Livewire\Attributes\Layout;
use Livewire\Volt\Component;

new #[Layout('components.layouts.auth')] class extends Component {
    public string $name = '';
    public string $email = '';
    public string $phone = '';
    public string $address = '';
    public string $password = '';
    public string $password_confirmation = '';

    /**
     * Handle an incoming client registration request.
     */
    public function register(): void
    {
        $validated = $this->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'string', 'lowercase', 'email', 'max:255', 'unique:' . User::class],
            'phone' => ['required', 'string', 'max:30'],
            'address' => ['required', 'string', 'max:255'],
            'password' => ['required', 'string', 'confirmed', Rules\Password::defaults()],
        ]);

        $validated['password'] = Hash::make($validated['password']);

        event(new Registered(($user = User::create($validated))));

        Auth::login($user);

        $this->redirect(route('dashboard', absolute: false), navigate: true);
    }
}; ?>

<div style="margin: 0; background-color: white; min-height: 100vh;">
    <div style="height: 10px; background-color: #082795; width: 100%;"></div>

    <div style="display: flex; justify-content: space-between; align-items: center; padding: 15px 30px; background-color: #ffffff; border-bottom: 1px solid #e0e0e0;">
        <div style="display: flex; align-items: center; gap: 10px;">
            <a href="{{ url('/') }}" wire:navigate style="text-decoration: none;">
                <img src="{{ asset('IMG/Isologotipo Horizontal.png') }}" width="120px" alt="Logo">
            </a>
        </div>
        <div style="display: flex; align-items: center; gap: 20px;">
            <span style="font-size: 13px; color: #555;">¿Ya tienes cuenta?</span>
            <a href="{{ route('login') }}" wire:navigate style="text-decoration: none; border: none; padding: 8px 16px; border-radius: 8px; color: #fff; font-size: 13px; font-weight: bold; background-color: #fa5a03;">Iniciar Sesión</a>
        </div>
    </div>

    <div style="background: white; padding: 30px; width: 450px; max-width: 92%; margin: 10px auto 40px auto; box-shadow: 0px 4px 20px rgba(0,0,0,0.1); border-radius: 20px; text-align: center;">
        <h2 style="font-size: 20px; margin-bottom: 5px; color: #111;">Registro de Cliente</h2>
        <p style="font-size: 11px; color: #666; margin-top: 0; margin-bottom: 25px;">Únete a K9 CONTROL para la gestión inteligente de cuidado de tus caninos</p>

        <form wire:submit="register" style="text-align: left;">
            <!-- Nombre Completo -->
            <div style="margin-bottom: 15px;">
                <label for="name" style="font-size: 11px; font-weight: bold; color: #333; display: block; margin-bottom: 5px;">Nombre Completo</label>
                <input
                    wire:model="name"
                    id="name"
                    type="text"
                    name="name"
                    placeholder="Ej. Carlos Mendoza"
                    required
                    autofocus
                    autocomplete="name"
                    style="border: 1px solid #d1d5db; border-radius: 8px; width: 100%; height: 35px; font-size: 12px; padding-left: 10px; box-sizing: border-box;"
                >
                @error('name')
                    <span style="display: block; font-size: 11px; color: #dc2626; margin-top: 4px;">{{ $message }}</span>
                @enderror
            </div>

            <!-- Correo Electrónico y Teléfono -->
            <div style="display: flex; gap: 15px; margin-bottom: 15px;">
                <div style="flex: 1;">
                    <label for="email" style="font-size: 11px; font-weight: bold; color: #333; display: block; margin-bottom: 5px;">Correo Electrónico</label>
                    <input
                        wire:model="email"
                        id="email"
                        type="email"
                        name="email"
                        placeholder="carlos@ejemplo.com"
                        required
                        autocomplete="email"
                        style="border: 1px solid #d1d5db; border-radius: 8px; width: 100%; height: 35px; font-size: 12px; padding-left: 10px; box-sizing: border-box;"
                    >
                    @error('email')
                        <span style="display: block; font-size: 11px; color: #dc2626; margin-top: 4px;">{{ $message }}</span>
                    @enderror
                </div>

                <div style="flex: 1;">
                    <label for="phone" style="font-size: 11px; font-weight: bold; color: #333; display: block; margin-bottom: 5px;">Teléfono</label>
                    <input
                        wire:model="phone"
                        id="phone"
                        type="tel"
                        name="phone"
                        placeholder="+57 300 123 4567"
                        required
                        autocomplete="tel"
                        style="border: 1px solid #d1d5db; border-radius: 8px; width: 100%; height: 35px; font-size: 12px; padding-left: 10px; box-sizing: border-box;"
                    >
                    @error('phone')
                        <span style="display: block; font-size: 11px; color: #dc2626; margin-top: 4px;">{{ $message }}</span>
                    @enderror
                </div>
            </div>

            <!-- Dirección -->
            <div style="margin-bottom: 15px;">
                <label for="address" style="font-size: 11px; font-weight: bold; color: #333; display: block; margin-bottom: 5px;">Dirección</label>
                <input
                    wire:model="address"
                    id="address"
                    type="text"
                    name="address"
                    placeholder="Calle 91A #91a 12, Chapinero, Capital District"
                    required
                    autocomplete="street-address"
                    style="border: 1px solid #d1d5db; border-radius: 8px; width: 100%; height: 35px; font-size: 12px; padding-left: 10px; box-sizing: border-box;"
                >
                @error('address')
                    <span style="display: block; font-size: 11px; color: #dc2626; margin-top: 4px;">{{ $message }}</span>
                @enderror
            </div>

            <!-- Contraseña y Confirmar Contraseña -->
            <div style="display: flex; gap: 15px; margin-bottom: 25px;">
                <div style="flex: 1;">
                    <label for="password" style="font-size: 11px; font-weight: bold; color: #333; display: block; margin-bottom: 5px;">Contraseña</label>
                    <input
                        wire:model="password"
                        id="password"
                        type="password"
                        name="password"
                        placeholder="Crea tu contraseña"
                        required
                        autocomplete="new-password"
                        style="border: 1px solid #d1d5db; border-radius: 8px; width: 100%; height: 35px; font-size: 12px; padding-left: 10px; box-sizing: border-box;"
                    >
                    @error('password')
                        <span style="display: block; font-size: 11px; color: #dc2626; margin-top: 4px;">{{ $message }}</span>
                    @enderror
                </div>

                <div style="flex: 1;">
                    <label for="password_confirmation" style="font-size: 11px; font-weight: bold; color: #333; display: block; margin-bottom: 5px;">Confirmar Contraseña</label>
                    <input
                        wire:model="password_confirmation"
                        id="password_confirmation"
                        type="password"
                        name="password_confirmation"
                        placeholder="Repite tu contraseña"
                        required
                        autocomplete="new-password"
                        style="border: 1px solid #d1d5db; border-radius: 8px; width: 100%; height: 35px; font-size: 12px; padding-left: 10px; box-sizing: border-box;"
                    >
                </div>
            </div>

            <button type="submit" style="background-color: #fa5a03; color: white; border-radius: 8px; width: 100%; height: 40px; font-size: 13px; font-weight: bold; border: none; cursor: pointer;">
                Registrarse
            </button>
        </form>

        <div style="margin-top: 15px;">
            <a href="{{ url('/') }}" wire:navigate style="text-decoration: none; font-size: 12px; color: #082795; font-weight: bold;">Volver al Inicio</a>
        </div>
    </div>
</div>