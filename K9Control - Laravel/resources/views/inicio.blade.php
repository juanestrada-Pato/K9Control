
<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>K9 Control | Perropolis Rey</title>

    <link rel="icon" href="{{ asset('IMG/Isotipo - K9 Control.png') }}" type="image/png">

    <link rel="stylesheet" href="{{ asset('css/k9control.css') }}?v={{ filemtime(public_path('css/k9control.css')) }}">
</head>

<body class="landing-body">

    <div class="top-blue-line"></div>


    <header class="landing-header">

        <a class="brand" href="{{ route('home') }}">
            <img src="{{ asset('IMG/Isologotipo Horizontal.png') }}" alt="K9 Control">
        </a>

        <nav>
            <a href="#funciones">Funciones</a>
            <a href="#servicios">Servicios</a>
            <a href="#nosotros">Nosotros</a>

            <a class="btn btn-outline" href="{{ route('login') }}">
                Iniciar sesión
            </a>

            <a class="btn btn-orange" href="{{ route('register') }}">
                Registrarse
            </a>
        </nav>

    </header>

    <main>

        <!-- BIENVENIDA -->

<section class="welcome-section">

    <div class="welcome-container">

        <div class="welcome-card">

            <div class="welcome-image">
                <img src="{{ asset('IMG/Logo - isotipo.png') }}" alt="K9 Control">
            </div>

            <div class="welcome-text">
                <h1>
                    <span>Bienvenido a</span>
                    <strong>K9 Control</strong>
                </h1>
            </div>

        </div>

    </div>

</section>


        <!-- PRESENTACION -->

        <section class="hero" id="nosotros">
            <div class="welcome-card hero-card" style="width: 100%; min-width: 1200px; margin: 0 auto;">

            <div class="hero-text">

                <span class="eyebrow">
                    PERROPOLIS REY · CUIDADO CANINO
                </span>

                <h2>
                    El cuidado de tu mascota,
                    <em>bajo control.</em>
                </h2>

                <p>
                    Una forma sencilla de registrar la información
                    de tus caninos, solicitar servicios y consultar
                    el progreso de cada atención.
                </p>

                <div class="hero-actions">

                    <a class="btn btn-orange" href="{{ route('register') }}">
                        Comenzar ahora
                    </a>

                    <a class="btn btn-outline" href="{{ route('login') }}">
                        Ya tengo una cuenta
                    </a>

                </div>

                <div class="hero-caption">
                    <span>●</span>
                    Información organizada para clientes y especialistas
                </div>

            </div>

            <div class="hero-visual">

                <div class="hero-orbit"></div>

                <div class="hero-panel">

                    <img src="{{ asset('IMG/Logo - isotipo.png') }}" alt="K9 Control">

                    <h2>K9 CONTROL</h2>

                    <div class="hero-feature">

                        <span>🐾</span>

                        <div>
                            <b>Información de tus mascotas</b>
                            <small>Datos, características y observaciones</small>
                        </div>

                    </div>

                    <div class="hero-feature">

                        <span>✓</span>

                        <div>
                            <b>Seguimiento de servicios</b>
                            <small>Consulta el estado de cada atención</small>
                        </div>

                    </div>

                </div>

            </div>
            </div>

        </section>

        <!-- FUNCIONES -->

        <section class="landing-features" id="funciones">

            <article>

                <span>🐕</span>

                <h3>Mis mascotas</h3>

                <p>
                    Registra y consulta los datos importantes
                    de tus caninos.
                </p>

            </article>

            <article>

                <span>◷</span>

                <h3>Seguimiento</h3>

                <p>
                    Consulta el avance y estado de los
                    servicios solicitados.
                </p>

            </article>

            <article>

                <span>▣</span>

                <h3>Información organizada</h3>

                <p>
                    Mantén centralizada la información
                    de clientes y mascotas.
                </p>

            </article>

        </section>

        <!-- SERVICIOS -->

        <section class="services-section" id="servicios">

            <div class="services-heading">

                <span class="eyebrow">PERROPOLIS REY</span>

                <h2>Nuestros servicios</h2>

                <p>
                    Conoce los servicios disponibles para el
                    cuidado y bienestar de tus mascotas.
                </p>

            </div>

            <div class="services-grid">

                @forelse($servicios as $servicio)

                    <article class="service-card">

                        <div class="service-icon">🐾</div>

                        <h3>{{ $servicio->nombre_servicio }}</h3>

                        <p>
                            {{ $servicio->descripcion ?: 'Servicio especializado para el cuidado de tu mascota.' }}
                        </p>

                    </article>

                @empty

                    <div class="services-empty">
                        Actualmente no hay servicios registrados.
                    </div>

                @endforelse

            </div>

            <div class="services-action">

                <a href="{{ route('login') }}" class="btn btn-orange">
                    Consultar nuestros servicios
                </a>

            </div>

        </section>

    </main>

    <!-- PIE DE PAGINA -->

    <footer class="landing-footer" id="footer">

        <div class="footer-brand">

            <img src="{{ asset('IMG/Isologotipo Horizontal.png') }}" alt="K9 Control">

            <p>Perropolis Rey · Cuidado canino</p>

        </div>

        <p>
            © {{ date('Y') }} K9 CONTROL.
            Todos los derechos reservados.
        </p>

    </footer>

</body>
</html>
