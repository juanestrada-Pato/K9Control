import 'package:flutter/material.dart';
import '../services/k9_api.dart';
import '../theme.dart';
import '../widgets/common.dart';

const clientItems = [
  (label: 'Inicio', icon: Icons.home_outlined),
  (label: 'Mascotas', icon: Icons.pets),
  (label: 'Servicios', icon: Icons.calendar_month_outlined),
  (label: 'Novedades', icon: Icons.notifications_none),
  (label: 'Perfil', icon: Icons.person_outline),
];

class ClientDashboard extends StatefulWidget {
  const ClientDashboard({super.key});
  @override
  State<ClientDashboard> createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  int index = 0;
  final pages = const [
    ClientHomeTab(),
    PetsTab(),
    ServicesTab(),
    NewsTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: BottomNav(
        selected: index,
        items: clientItems,
        onTap: (value) => setState(() => index = value),
      ),
    );
  }
}

// ---------------------------------------------------------------- Inicio

Future<Map<String, dynamic>> _cargarInicio() async {
  final r = await Future.wait<Object?>([
    K9Api.usuarioGuardado(),
    K9Api.lista('mascotas'),
    K9Api.lista('procedimientos'),
    K9Api.lista('novedades'),
  ]);
  return {
    'usuario': r[0],
    'mascotas': r[1],
    'procedimientos': r[2],
    'novedades': r[3],
  };
}

class ClientHomeTab extends StatelessWidget {
  const ClientHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return K9Loader<Map<String, dynamic>>(
      load: _cargarInicio,
      builder: (context, data, reload) {
        final usuario = data['usuario'] as Map<String, dynamic>?;
        final mascotas = data['mascotas'] as List<Map<String, dynamic>>;
        final procs = data['procedimientos'] as List<Map<String, dynamic>>;
        final novedades = data['novedades'] as List<Map<String, dynamic>>;
        final hoy = isoFecha(DateTime.now());

        final enProceso = procs.where((p) => p['estado'] == 'En Proceso').toList();
        final proximas = procs
            .where((p) => p['estado'] == 'Pendiente' && soloFecha(p['fecha_fin']).compareTo(hoy) >= 0)
            .length;
        final primera = enProceso.isNotEmpty ? enProceso.first : null;
        final mascotaHero = primera != null && primera['mascota'] is Map
            ? primera['mascota'] as Map
            : const {};
        final servicioHero = primera != null && primera['servicio'] is Map
            ? primera['servicio'] as Map
            : const {};
        final ultima = novedades.isNotEmpty ? novedades.first : null;

        return RefreshIndicator(
          onRefresh: reload,
          child: ListView(
            children: [
              K9Header(
                  title: 'Hola, ${usuario?['nombre'] ?? ''}',
                  subtitle: 'Todo sobre su bienestar, en un lugar.',
                  action: const Icon(Icons.notifications_none, color: Colors.white)),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    K9Card(
                      color: const Color(0xFFFFF0E5),
                      child: primera != null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${mascotaHero['nombre'] ?? ''} · HOY'.toUpperCase(),
                                    style: const TextStyle(
                                        color: k9Blue, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 12),
                                const Text('En buenas manos.',
                                    style: TextStyle(
                                        color: k9Blue,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold)),
                                Chip(
                                    label: Text('${servicioHero['nombre_servicio'] ?? 'Servicio'} · En proceso'),
                                    avatar: const Icon(Icons.circle, color: k9Orange, size: 10)),
                              ],
                            )
                          : const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('SIN SERVICIOS EN CURSO',
                                    style: TextStyle(
                                        color: k9Blue, fontWeight: FontWeight.bold)),
                                SizedBox(height: 12),
                                Text('Agenda un servicio para tu mascota.',
                                    style: TextStyle(
                                        color: k9Blue,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                            child: StatCard(
                                value: '${mascotas.length}',
                                label: 'Mascotas registradas')),
                        const SizedBox(width: 12),
                        Expanded(
                            child: StatCard(
                                value: '$proximas',
                                label: 'Servicios próximos',
                                color: const Color(0xFFFFE0C8))),
                      ],
                    ),
                    const SizedBox(height: 25),
                    const Align(
                        alignment: Alignment.centerLeft,
                        child: SectionTitle('¿Qué quieres hacer?')),
                    Row(
                      children: [
                        Expanded(
                          child: ActionTile(
                            icon: Icons.calendar_month,
                            title: 'Agendar servicio',
                            onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const AppointmentScreen()))
                                .then((_) => reload()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ActionTile(
                            icon: Icons.access_time,
                            title: 'Ver seguimiento',
                            onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const TrackingScreen()))
                                .then((_) => reload()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),
                    const Align(
                        alignment: Alignment.centerLeft,
                        child: SectionTitle('Notificaciones recientes')),
                    if (ultima == null)
                      const EmptyNote('Aún no hay novedades de tus mascotas.')
                    else
                      K9Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('●  ${ultima['tipo_novedad']}',
                                style: const TextStyle(
                                    color: k9Blue, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            Text('${ultima['descripcion']}'),
                            const SizedBox(height: 10),
                            Text(
                                '${(ultima['mascota'] is Map ? (ultima['mascota'] as Map)['nombre'] : '') ?? ''} · ${fmtFecha(ultima['fecha'])}'),
                          ],
                        ),
                      )
                  ],
                ),
              )
            ],
          ),
        );
      },
    );
  }
}

class StatCard extends StatelessWidget {
  final String value, label;
  final Color color;
  const StatCard(
      {super.key,
      required this.value,
      required this.label,
      this.color = Colors.white});
  @override
  Widget build(BuildContext context) => K9Card(
        color: color,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
              style: const TextStyle(
                  color: k9Blue, fontSize: 29, fontWeight: FontWeight.bold)),
          Text(label),
        ]),
      );
}

class ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const ActionTile(
      {super.key, required this.icon, required this.title, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: K9Card(
          color: const Color(0xFFFFD0AD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: k9Blue, size: 28),
              const SizedBox(height: 15),
              Text(title,
                  style: const TextStyle(
                      color: k9Blue, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
}

// ---------------------------------------------------------------- Mascotas

String _estadoMascota(Map<String, dynamic> m) {
  if (((m['procedimientos_en_proceso'] ?? 0) as num) > 0) return 'En guardería';
  if (((m['procedimientos_activos'] ?? 0) as num) > 0) return 'Servicio agendado';
  return 'En casa';
}

class PetsTab extends StatefulWidget {
  const PetsTab({super.key});
  @override
  State<PetsTab> createState() => _PetsTabState();
}

class _PetsTabState extends State<PetsTab> {
  String query = '';

  @override
  Widget build(BuildContext context) => K9Loader<List<Map<String, dynamic>>>(
        load: () => K9Api.lista('mascotas'),
        builder: (context, mascotas, reload) {
          final filtradas = mascotas
              .where((m) => '${m['nombre']}'.toLowerCase().contains(query.toLowerCase()))
              .toList();
          return Column(
            children: [
              K9Header(
                  title: 'Mis mascotas',
                  subtitle: mascotas.length == 1
                      ? '1 compañero, todo su cuidado.'
                      : '${mascotas.length} compañeros, todo su cuidado.',
                  action: const Icon(Icons.notifications_none, color: Colors.white)),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: reload,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      TextField(
                        onChanged: (v) => setState(() => query = v),
                        decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search, color: k9Blue),
                            hintText: 'Buscar por nombre'),
                      ),
                      const SizedBox(height: 18),
                      if (filtradas.isEmpty)
                        EmptyNote(mascotas.isEmpty
                            ? 'Aún no tienes mascotas registradas.'
                            : 'No se encontraron mascotas con ese nombre.'),
                      ...filtradas.map((m) => PetCard(
                            name: '${m['nombre']}',
                            detail: '${m['raza']} · ${m['edad']}',
                            status: _estadoMascota(m),
                            onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => PetDetailScreen(mascota: m)))
                                .then((_) => reload()),
                          )),
                      const SizedBox(height: 15),
                      const K9Card(
                          child: Text(
                              'Sus cuidados, siempre al día\nActualiza precauciones y necesidades.')),
                      const SizedBox(height: 18),
                      K9Button(
                        text: 'Registrar mascota',
                        onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const PetFormScreen()))
                            .then((_) => reload()),
                      ),
                    ],
                  ),
                ),
              )
            ],
          );
        },
      );
}

class PetCard extends StatelessWidget {
  final String name, detail, status;
  final VoidCallback onTap;
  const PetCard(
      {super.key,
      required this.name,
      required this.detail,
      required this.status,
      required this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: InkWell(
          onTap: onTap,
          child: K9Card(
            child: Row(
              children: [
                const PlaceholderPhoto(label: 'Foto mascota'),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              color: k9Blue,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 7),
                      Text(detail),
                      const SizedBox(height: 8),
                      Chip(
                          label: Text(status),
                          avatar: const Icon(Icons.circle,
                              color: k9Orange, size: 10)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: k9Blue),
              ],
            ),
          ),
        ),
      );
}

class PetDetailScreen extends StatelessWidget {
  final Map<String, dynamic> mascota;
  const PetDetailScreen({super.key, required this.mascota});

  @override
  Widget build(BuildContext context) {
    final precauciones = (mascota['precauciones'] ?? '').toString().trim();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            K9Header(
                title: 'Ficha de ${mascota['nombre']}',
                subtitle: 'Información y cuidados especiales.',
                showBack: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      const PlaceholderPhoto(label: 'Foto mascota', height: 110),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${mascota['raza']}',
                                style: const TextStyle(
                                    color: k9Blue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20)),
                            Text(_estadoMascota(mascota)),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 18),
                  StatCard(value: '${mascota['edad']}', label: 'Edad'),
                  const SizedBox(height: 18),
                  K9Card(
                      child: Text(
                          'Precauciones\n${precauciones.isEmpty ? 'Sin precauciones registradas.' : precauciones}')),
                  const SizedBox(height: 15),
                  K9Button(
                      text: 'Actualizar información',
                      secondary: true,
                      onPressed: () async {
                        final guardado = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                                builder: (_) => PetFormScreen(mascota: mascota)));
                        if (guardado == true && context.mounted) {
                          Navigator.pop(context, true);
                        }
                      }),
                  const SizedBox(height: 10),
                  K9Button(
                      text: 'Consultar servicios',
                      onPressed: () => Navigator.pop(context)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class PetFormScreen extends StatefulWidget {
  final Map<String, dynamic>? mascota;
  const PetFormScreen({super.key, this.mascota});
  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  late final nombre = TextEditingController(text: '${widget.mascota?['nombre'] ?? ''}');
  late final raza = TextEditingController(text: '${widget.mascota?['raza'] ?? ''}');
  late final edad = TextEditingController(text: '${widget.mascota?['edad'] ?? ''}');
  late final precauciones =
      TextEditingController(text: '${widget.mascota?['precauciones'] ?? ''}');
  bool guardando = false;

  bool get editando => widget.mascota != null;

  @override
  void dispose() {
    nombre.dispose();
    raza.dispose();
    edad.dispose();
    precauciones.dispose();
    super.dispose();
  }

  Future<void> guardar() async {
    if (nombre.text.trim().isEmpty || raza.text.trim().isEmpty || edad.text.trim().isEmpty) {
      showK9Message(context, 'Completa nombre, raza y edad.');
      return;
    }
    setState(() => guardando = true);
    final datos = {
      'nombre': nombre.text.trim(),
      'raza': raza.text.trim(),
      'edad': edad.text.trim(),
      'precauciones': precauciones.text.trim().isEmpty ? null : precauciones.text.trim(),
    };
    try {
      final respuesta = editando
          ? await K9Api.put('mascotas/${widget.mascota!['id_mascota']}', datos)
          : await K9Api.post('mascotas', datos);
      if (!mounted) return;
      showK9Message(context, respuesta['message']?.toString() ?? 'Mascota guardada.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showK9Message(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              K9Header(
                  title: editando ? 'Actualizar mascota' : 'Registrar mascota',
                  subtitle: 'Completa su información de cuidado.',
                  showBack: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const PlaceholderPhoto(label: 'Añadir fotografía', height: 90),
                    const SizedBox(height: 15),
                    FormFieldBox(
                        label: 'Nombre *',
                        hint: 'Nombre de tu mascota',
                        controller: nombre,
                        maxLength: 100),
                    FormFieldBox(
                        label: 'Raza *',
                        hint: 'Ej: Golden retriever',
                        controller: raza,
                        maxLength: 100),
                    FormFieldBox(
                        label: 'Edad *',
                        hint: 'Ej: 2 años',
                        controller: edad,
                        maxLength: 11),
                    FormFieldBox(
                        label: 'Precauciones y necesidades',
                        hint: 'Alergias, medicación o cuidados',
                        controller: precauciones,
                        maxLength: 300,
                        lines: 3),
                    K9Button(
                        text: guardando ? 'Guardando...' : 'Guardar mascota',
                        onPressed: guardando ? () {} : guardar),
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'))
                  ],
                ),
              )
            ],
          ),
        ),
      );
}

class FormFieldBox extends StatelessWidget {
  final String label, hint;
  final int lines;
  final int? maxLength;
  final TextEditingController? controller;
  const FormFieldBox(
      {super.key,
      required this.label,
      required this.hint,
      this.lines = 1,
      this.maxLength,
      this.controller});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          TextField(
            controller: controller,
            maxLines: lines,
            maxLength: maxLength,
            decoration: InputDecoration(hintText: hint, counterText: ''),
          )
        ]),
      );
}

// ---------------------------------------------------------------- Servicios

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});
  @override
  Widget build(BuildContext context) => K9Loader<List<Map<String, dynamic>>>(
        load: () => K9Api.lista('servicios'),
        builder: (context, servicios, reload) => Column(
          children: [
            const K9Header(
                title: 'Servicios',
                subtitle: 'Cuidado pensado para cada mascota.',
                action: Icon(Icons.notifications_none, color: Colors.white)),
            Expanded(
              child: RefreshIndicator(
                onRefresh: reload,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const SectionTitle('Nuestros servicios'),
                    if (servicios.isEmpty)
                      const EmptyNote('No hay servicios disponibles por ahora.'),
                    ...servicios.map((s) =>
                        serviceCard('${s['nombre_servicio']}', '${s['descripcion']}')),
                    const SizedBox(height: 20),
                    K9Button(
                        text: 'Programar un servicio',
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AppointmentScreen())))
                  ],
                ),
              ),
            )
          ],
        ),
      );
}

Widget serviceCard(String title, String description) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: K9Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: k9Blue, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 7),
            Text(description),
          ],
        ),
      ),
    );

// ---------------------------------------------------------------- Agendar

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});
  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  static const horarios = ['08:00', '10:00', '14:00'];
  static const diasCortos = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

  late final List<DateTime> fechas = List.generate(
      7, (i) => DateTime.now().add(Duration(days: i)));
  late DateTime fecha = fechas.first;
  String hora = horarios.first;
  int? idMascota;
  int? idServicio;
  bool guardando = false;

  Future<Map<String, List<Map<String, dynamic>>>> _cargar() async {
    final r = await Future.wait([K9Api.lista('mascotas'), K9Api.lista('servicios')]);
    return {'mascotas': r[0], 'servicios': r[1]};
  }

  Future<void> confirmar() async {
    if (idMascota == null || idServicio == null) {
      showK9Message(context, 'Selecciona la mascota y el servicio.');
      return;
    }
    setState(() => guardando = true);
    try {
      final respuesta = await K9Api.post('procedimientos', {
        'id_mascota': idMascota,
        'id_servicio': idServicio,
        'fecha_inicio': isoFecha(fecha),
        'hora_inicio': hora,
      });
      if (!mounted) return;
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => AppointmentConfirmedScreen(
                  procedimiento: Map<String, dynamic>.from(respuesta['data']))));
    } catch (e) {
      if (mounted) showK9Message(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const K9Header(
                  title: 'Agendar servicio',
                  subtitle: 'Elige cuándo cuidamos de tu mascota.',
                  showBack: true),
              Expanded(
                child: K9Loader<Map<String, List<Map<String, dynamic>>>>(
                  load: _cargar,
                  builder: (context, datos, reload) {
                    final mascotas = datos['mascotas']!;
                    final servicios = datos['servicios']!;
                    if (mascotas.isEmpty || servicios.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(20),
                        child: EmptyNote(mascotas.isEmpty
                            ? 'Primero registra una mascota para agendar un servicio.'
                            : 'No hay servicios disponibles por ahora.'),
                      );
                    }
                    idMascota ??= mascotas.first['id_mascota'] as int;
                    idServicio ??= servicios.first['id_servicio'] as int;
                    final mascota = mascotas.firstWhere((m) => m['id_mascota'] == idMascota);
                    final servicio = servicios.firstWhere((s) => s['id_servicio'] == idServicio);
                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const SectionTitle('Mascota'),
                        Wrap(
                          spacing: 8,
                          children: mascotas
                              .map((m) => ChoiceChip(
                                    label: Text('${m['nombre']}'),
                                    selected: idMascota == m['id_mascota'],
                                    onSelected: (_) =>
                                        setState(() => idMascota = m['id_mascota'] as int),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                        const SectionTitle('Servicio'),
                        Wrap(
                          spacing: 8,
                          children: servicios
                              .map((s) => ChoiceChip(
                                    label: Text('${s['nombre_servicio']}'),
                                    selected: idServicio == s['id_servicio'],
                                    onSelected: (_) =>
                                        setState(() => idServicio = s['id_servicio'] as int),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                        const SectionTitle('Fecha'),
                        const Text('Selecciona una fecha disponible'),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: fechas
                              .map((d) => ChoiceChip(
                                    label: Text('${diasCortos[d.weekday - 1]} ${d.day}'),
                                    selected: isoFecha(fecha) == isoFecha(d),
                                    onSelected: (_) => setState(() => fecha = d),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 22),
                        const SectionTitle('Horario de llegada'),
                        Wrap(
                          spacing: 8,
                          children: horarios
                              .map((h) => ChoiceChip(
                                    label: Text(h),
                                    selected: hora == h,
                                    onSelected: (_) => setState(() => hora = h),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                        K9Card(
                            child: Text(
                                'Tu selección\n${fmtFecha(isoFecha(fecha))} · $hora\n${servicio['nombre_servicio']} · ${mascota['nombre']}',
                                style: const TextStyle(height: 1.7))),
                        const SizedBox(height: 20),
                        K9Button(
                            text: guardando ? 'Agendando...' : 'Confirmar servicio',
                            onPressed: guardando ? () {} : confirmar),
                      ],
                    );
                  },
                ),
              )
            ],
          ),
        ),
      );
}

class AppointmentConfirmedScreen extends StatelessWidget {
  final Map<String, dynamic> procedimiento;
  const AppointmentConfirmedScreen({super.key, required this.procedimiento});

  @override
  Widget build(BuildContext context) {
    final mascota = procedimiento['mascota'] is Map ? procedimiento['mascota'] as Map : const {};
    final servicio = procedimiento['servicio'] is Map ? procedimiento['servicio'] as Map : const {};
    final hora = fmtHora(procedimiento['hora_inicio']);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const K9Header(
                title: 'Servicio agendado',
                subtitle: 'Todo listo para su próxima visita.',
                showBack: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  const Icon(Icons.check_circle, color: k9Blue, size: 90),
                  Text('¡Te esperamos, ${mascota['nombre'] ?? ''}!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: k9Blue,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 22),
                  K9Card(
                      child: Text(
                          'SERVICIO #${procedimiento['id_procedimiento']}\n\nEstado: ${procedimiento['estado']}\n\nMascota: ${mascota['nombre'] ?? ''} · ${mascota['raza'] ?? ''}\n\nServicio: ${servicio['nombre_servicio'] ?? ''}\n\nFecha: ${rangoFechas(procedimiento)}${hora.isNotEmpty ? ' · $hora' : ''}')),
                  const SizedBox(height: 25),
                  K9Button(
                      text: 'Volver al inicio',
                      onPressed: () => Navigator.popUntil(
                          context, (route) => route.isFirst)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Seguimiento

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const K9Header(
                  title: 'Seguimiento',
                  subtitle: 'Así van los servicios de tus mascotas.',
                  showBack: true),
              Expanded(
                child: K9Loader<List<Map<String, dynamic>>>(
                  load: () => K9Api.lista('procedimientos'),
                  builder: (context, procs, reload) {
                    final hoy = isoFecha(DateTime.now());
                    final vigentes = procs
                        .where((p) => soloFecha(p['fecha_fin']).compareTo(hoy) >= 0)
                        .toList();
                    final historial = procs
                        .where((p) => soloFecha(p['fecha_fin']).compareTo(hoy) < 0)
                        .toList();
                    final realizados =
                        vigentes.where((p) => p['estado'] == 'Realizado').length;
                    return RefreshIndicator(
                      onRefresh: reload,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          const SectionTitle('Servicios vigentes'),
                          if (vigentes.isEmpty)
                            const EmptyNote('No tienes servicios vigentes.')
                          else ...[
                            Text(
                                '$realizados de ${vigentes.length} servicios realizados',
                                style: const TextStyle(
                                    color: k9Blue, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            LinearProgressIndicator(
                                value: realizados / vigentes.length,
                                color: k9Orange,
                                minHeight: 8),
                            const SizedBox(height: 14),
                            ...vigentes.map((p) => ProcedimientoCard(procedimiento: p)),
                          ],
                          if (historial.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const SectionTitle('Historial'),
                            ...historial.map((p) => ProcedimientoCard(procedimiento: p)),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              )
            ],
          ),
        ),
      );
}

// ---------------------------------------------------------------- Novedades

class NewsTab extends StatelessWidget {
  const NewsTab({super.key});
  @override
  Widget build(BuildContext context) => K9Loader<List<Map<String, dynamic>>>(
        load: () => K9Api.lista('novedades'),
        builder: (context, novedades, reload) => Column(
          children: [
            const K9Header(
                title: 'Novedades',
                subtitle: 'Cada detalle de su día, contigo.',
                action: Icon(Icons.notifications_none, color: Colors.white)),
            Expanded(
              child: RefreshIndicator(
                onRefresh: reload,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (novedades.isEmpty)
                      const EmptyNote('Aún no hay novedades de tus mascotas.'),
                    ...novedades.map((n) => Padding(
                          padding: const EdgeInsets.only(bottom: 15),
                          child: K9Card(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('●  ${n['tipo_novedad']}',
                                  style: const TextStyle(
                                      color: k9Blue, fontWeight: FontWeight.bold)),
                              Text(
                                  '${fmtFecha(n['fecha'])} · ${(n['mascota'] is Map ? (n['mascota'] as Map)['nombre'] : '') ?? ''}'),
                              const SizedBox(height: 10),
                              Text('${n['descripcion']}'),
                            ],
                          )),
                        )),
                  ],
                ),
              ),
            )
          ],
        ),
      );
}

// ---------------------------------------------------------------- Perfil

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});
  @override
  Widget build(BuildContext context) => K9Loader<Map<String, dynamic>>(
        load: () async {
          final body = await K9Api.get('me');
          return Map<String, dynamic>.from(body['usuario']);
        },
        builder: (context, u, reload) => Column(
          children: [
            const K9Header(
                title: 'Mi perfil',
                subtitle: 'Tu información siempre a mano.',
                action: Icon(Icons.notifications_none, color: Colors.white)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const PlaceholderPhoto(label: 'Foto de perfil', height: 110),
                  const SizedBox(height: 15),
                  Text('${u['nombre_completo']}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: k9Blue,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  Text('${u['rol']} de Perropolis Rey',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  K9Card(
                      child: Text(
                          'Datos de contacto\n\nCorreo electrónico\n${u['correo']}\n\nTeléfono · ${u['telefono']}\n\nDirección · ${u['direccion']}')),
                  const SizedBox(height: 15),
                  K9Button(
                      text: 'Editar información',
                      onPressed: () => showK9Message(
                          context, 'Edición de perfil pendiente de conectar.')),
                  const SizedBox(height: 10),
                  K9Button(
                      text: 'Cerrar sesión',
                      secondary: true,
                      onPressed: () => cerrarSesion(context)),
                ],
              ),
            )
          ],
        ),
      );
}
