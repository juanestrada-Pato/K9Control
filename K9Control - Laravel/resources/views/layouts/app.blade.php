<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>K9 Control</title><link rel="stylesheet" href="{{ asset('css/k9control.css') }}">
    @livewireStyles
</head>
<body class="app-body">
<div class="app-shell">
    <aside class="sidebar">
        <a href="{{ route('dashboard') }}" class="sidebar-brand"><img src="{{ asset('IMG/Isologotipo - K9 Control.png') }}" alt="K9 Control"><span>K9 CONTROL</span></a>
        @php($role = auth()->user()->rol?->nombre_rol)
        @if($role === 'Administrador')
            <a class="side-link {{ request()->routeIs('dashboard') ? 'active' : '' }}" href="{{ route('dashboard') }}"><span class="side-icon">⌂</span>Panel principal</a>
            <a class="side-link {{ request()->is('admin/gestion/clientes') ? 'active' : '' }}" href="{{ route('admin.clientes') }}"><span class="side-icon">♙</span>Clientes</a>
            <a class="side-link {{ request()->is('admin/gestion/servicios') ? 'active' : '' }}" href="{{ route('admin.servicios') }}"><span class="side-icon">✂</span>Servicios</a>
            <a class="side-link {{ request()->routeIs('admin.procesos') ? 'active' : '' }}" href="{{ route('admin.procesos') }}"><span class="side-icon">⌁</span>Procesos</a>
            <a class="side-link {{ request()->is('admin/gestion/especialistas') ? 'active' : '' }}" href="{{ route('admin.especialistas') }}"><span class="side-icon">♙</span>Especialistas</a>
            @foreach(\App\Support\Crud::TITULOS as $k => $t)@continue(in_array($k, ['clientes','servicios','especialistas']))<a class="side-link {{ request()->is('admin/gestion/'.$k) ? 'active' : '' }}" href="{{ route('admin.gestion', $k) }}"><span class="side-icon">▤</span>{{ $t }}</a>@endforeach
            <a class="side-link {{ request()->routeIs('admin.reportes') ? 'active' : '' }}" href="{{ route('admin.reportes') }}"><span class="side-icon">▥</span>Reportes</a>
        @elseif($role === 'Especialista')
            <a class="side-link {{ request()->routeIs('dashboard') ? 'active' : '' }}" href="{{ route('dashboard') }}"><span class="side-icon">▦</span>Mi panel</a>
            <a class="side-link {{ request()->routeIs('especialista.agenda') ? 'active' : '' }}" href="{{ route('especialista.agenda') }}"><span class="side-icon">◷</span>Servicios asignados</a>
        @else
            <a class="side-link {{ request()->routeIs('dashboard','cliente.mascotas') ? 'active' : '' }}" href="{{ route('cliente.mascotas') }}"><span class="side-icon">♧</span>Mis mascotas</a>
            <a class="side-link {{ request()->routeIs('cliente.servicios') ? 'active' : '' }}" href="{{ route('cliente.servicios') }}"><span class="side-icon">✂</span>Servicios y citas</a>
            <a class="side-link {{ request()->routeIs('cliente.estado') ? 'active' : '' }}" href="{{ route('cliente.estado') }}"><span class="side-icon">◷</span>Estado del servicio</a>
        @endif
        <form method="POST" action="{{ route('logout') }}" class="logout-form">@csrf<button class="side-link logout"><span class="side-icon">⇥</span>Cerrar sesión</button></form>
    </aside>
    <main class="main-area">
        <header class="topbar"><div class="topbar-title">K9 CONTROL <span>/ Perropolis Rey</span></div><div class="user-info"><div class="avatar">{{ strtoupper(substr(auth()->user()->nombre,0,1)) }}</div><div><b>{{ auth()->user()->nombreCompleto() }}</b><small>{{ $role }}</small></div></div></header>
        <section class="page-content">{{ $slot }}</section>
    </main>
</div>
@livewireScripts
</body>
</html>
