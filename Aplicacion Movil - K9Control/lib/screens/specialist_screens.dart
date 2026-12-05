import 'package:flutter/material.dart';
import '../services/k9_api.dart';
import '../theme.dart';
import '../widgets/common.dart';

class SpecialistDashboard extends StatefulWidget {
  const SpecialistDashboard({super.key});
  @override
  State<SpecialistDashboard> createState() => _SpecialistDashboardState();
}

class _SpecialistDashboardState extends State<SpecialistDashboard> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      const SpecialistHomeTab(),
      const AssignedPetsTab(),
      const SpecialistNewsTab(),
    ];
    return Scaffold(
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: BottomNav(
        selected: index,
        items: const [
          (label: 'Jornada', icon: Icons.home_outlined),
          (label: 'Asignadas', icon: Icons.pets),
          (label: 'Novedades', icon: Icons.notifications_none),
          (label: 'Salir', icon: Icons.logout),
        ],
        onTap: (value) {
          if (value == 3) {
            cerrarSesion(context);
          } else {
            setState(() => index = value);
          }
        },
      ),
    );
  }
}

// ---------------------------------------------------------------- Jornada

Future<Map<String, dynamic>> _cargarJornada() async {
  final r = await Future.wait<Object?>([
    K9Api.usuarioGuardado(),
    K9Api.lista('procedimientos'),
  ]);
  return {'usuario': r[0], 'procedimientos': r[1]};
}

class SpecialistHomeTab extends StatelessWidget {
  const SpecialistHomeTab({super.key});

  @override
  Widget build(BuildContext context) => K9Loader<Map<String, dynamic>>(
        load: _cargarJornada,
        builder: (context, data, reload) {
          final usuario = data['usuario'] as Map<String, dynamic>?;
          final procs = data['procedimientos'] as List<Map<String, dynamic>>;
          final hoy = isoFecha(DateTime.now());

          final deHoy = procs
              .where((p) =>
                  p['estado'] != 'Cancelado' &&
                  soloFecha(p['fecha_inicio']).compareTo(hoy) <= 0 &&
                  soloFecha(p['fecha_fin']).compareTo(hoy) >= 0)
              .toList()
            ..sort((a, b) => fmtHora(a['hora_inicio']).compareTo(fmtHora(b['hora_inicio'])));
          final proximos = procs
              .where((p) => esActivo(p) && soloFecha(p['fecha_inicio']).compareTo(hoy) > 0)
              .toList()
            ..sort((a, b) => soloFecha(a['fecha_inicio']).compareTo(soloFecha(b['fecha_inicio'])));

          final enProceso = deHoy.where((p) => p['estado'] == 'En Proceso').length;
          final pendientes = deHoy.where((p) => p['estado'] == 'Pendiente').length;

          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
              children: [
                K9Header(
                    title: 'Hola, ${usuario?['nombre'] ?? ''}',
                    subtitle: 'Tu jornada · Especialista',
                    action: const Icon(Icons.notifications_none, color: Colors.white)),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: StatSmall(value: '${deHoy.length}', label: 'Asignadas')),
                          const SizedBox(width: 8),
                          Expanded(child: StatSmall(value: '$enProceso', label: 'En proceso', orange: true)),
                          const SizedBox(width: 8),
                          Expanded(child: StatSmall(value: '$pendientes', label: 'Pendientes')),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const Align(
                          alignment: Alignment.centerLeft,
                          child: SectionTitle('Servicios de hoy')),
                      Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Hoy, ${fechaLarga(DateTime.now())}')),
                      const SizedBox(height: 12),
                      if (deHoy.isEmpty)
                        const EmptyNote('No tienes servicios asignados para hoy.'),
                      ...deHoy.map((p) => _servicioDeHoy(context, p, reload)),
                      if (proximos.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        const Align(
                            alignment: Alignment.centerLeft,
                            child: SectionTitle('Próximos servicios')),
                        ...proximos.take(5).map((p) => ProcedimientoCard(procedimiento: p)),
                      ],
                      const SizedBox(height: 18),
                      K9Button(
                          text: 'Registrar novedad',
                          onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const RegisterNewsScreen()))
                              .then((_) => reload())),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      );

  Widget _servicioDeHoy(BuildContext context, Map<String, dynamic> p, Future<void> Function() reload) {
    final mascota = p['mascota'] is Map ? Map<String, dynamic>.from(p['mascota']) : <String, dynamic>{};
    final servicio = p['servicio'] is Map ? p['servicio'] as Map : const {};
    final hora = fmtHora(p['hora_inicio']);
    final precauciones = (mascota['precauciones'] ?? '').toString().trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: K9Card(
        color: p['estado'] == 'En Proceso' ? const Color(0xFFFFF0E5) : Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${mascota['nombre'] ?? ''}',
                style: const TextStyle(
                    color: k9Blue, fontSize: 21, fontWeight: FontWeight.bold)),
            Text('${nombreDe(mascota['usuario'])}${hora.isNotEmpty ? ' · $hora' : ''}'),
            Text('${servicio['nombre_servicio'] ?? ''}${precauciones.isNotEmpty ? ' · $precauciones' : ''}'),
            Text('Estado: ${p['estado']}'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => SpecialistPetFile(mascota: mascota))),
                    child: const Text('Ver ficha'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => UpdateServiceScreen(procedimiento: p)))
                        .then((_) => reload()),
                    child: const Text('Actualizar'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class StatSmall extends StatelessWidget {
  final String value, label;
  final bool orange;
  const StatSmall(
      {super.key, required this.value, required this.label, this.orange = false});
  @override
  Widget build(BuildContext context) => K9Card(
        color: orange ? const Color(0xFFFFE0C8) : Colors.white,
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  color: k9Blue, fontSize: 25, fontWeight: FontWeight.bold)),
          Text(label, textAlign: TextAlign.center),
        ]),
      );
}

// ---------------------------------------------------------------- Asignadas

class AssignedPetsTab extends StatelessWidget {
  const AssignedPetsTab({super.key});
  @override
  Widget build(BuildContext context) => K9Loader<List<Map<String, dynamic>>>(
        load: () => K9Api.lista('mascotas'),
        builder: (context, mascotas, reload) => Column(
          children: [
            const K9Header(
                title: 'Mascotas asignadas',
                subtitle: 'Consulta las fichas de cuidado.'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: reload,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (mascotas.isEmpty)
                      const EmptyNote('No tienes mascotas asignadas.'),
                    ...mascotas.map((m) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => SpecialistPetFile(mascota: m))),
                            child: K9Card(
                                child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                      '${m['nombre']} · ${m['raza']}\nPropietario: ${nombreDe(m['usuario'])}'),
                                ),
                                const Icon(Icons.chevron_right, color: k9Blue),
                              ],
                            )),
                          ),
                        )),
                  ],
                ),
              ),
            )
          ],
        ),
      );
}

// ---------------------------------------------------------------- Novedades

class SpecialistNewsTab extends StatelessWidget {
  const SpecialistNewsTab({super.key});
  @override
  Widget build(BuildContext context) => K9Loader<List<Map<String, dynamic>>>(
        load: () => K9Api.lista('novedades'),
        builder: (context, novedades, reload) => Column(
          children: [
            const K9Header(
                title: 'Novedades',
                subtitle: 'Publicaciones para los propietarios.'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: reload,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    K9Button(
                        text: 'Registrar novedad',
                        onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const RegisterNewsScreen()))
                            .then((_) => reload())),
                    const SizedBox(height: 18),
                    if (novedades.isEmpty)
                      const EmptyNote('Aún no hay novedades registradas.'),
                    ...novedades.map((n) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: K9Card(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('●  ${n['tipo_novedad']}',
                                  style: const TextStyle(
                                      color: k9Blue, fontWeight: FontWeight.bold)),
                              Text(
                                  '${fmtFecha(n['fecha'])} · ${(n['mascota'] is Map ? (n['mascota'] as Map)['nombre'] : '') ?? ''}'),
                              const SizedBox(height: 8),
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

// ---------------------------------------------------------------- Ficha

class SpecialistPetFile extends StatelessWidget {
  final Map<String, dynamic> mascota;
  const SpecialistPetFile({super.key, required this.mascota});

  @override
  Widget build(BuildContext context) {
    final precauciones = (mascota['precauciones'] ?? '').toString().trim();
    final duenio = nombreDe(mascota['usuario']);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            K9Header(
                title: 'Ficha de ${mascota['nombre']}',
                subtitle: 'Ficha de cuidado',
                showBack: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  PlaceholderPhoto(label: 'Foto de ${mascota['nombre']}', height: 110),
                  const SizedBox(height: 15),
                  Text('${mascota['nombre']} · ${mascota['raza']}',
                      style: const TextStyle(
                          color: k9Blue, fontWeight: FontWeight.bold, fontSize: 22)),
                  const SizedBox(height: 10),
                  K9Card(
                      child: Text(
                          '${mascota['edad']}${duenio.isNotEmpty ? ' · Propietario: $duenio' : ''}\n\nPrecauciones\n${precauciones.isEmpty ? 'Sin precauciones registradas.' : precauciones}')),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Actualizar servicio

class UpdateServiceScreen extends StatefulWidget {
  final Map<String, dynamic> procedimiento;
  const UpdateServiceScreen({super.key, required this.procedimiento});
  @override
  State<UpdateServiceScreen> createState() => _UpdateServiceScreenState();
}

class _UpdateServiceScreenState extends State<UpdateServiceScreen> {
  static const estados = ['Pendiente', 'En Proceso', 'Realizado', 'Cancelado'];
  late String status = estados.contains(widget.procedimiento['estado'])
      ? widget.procedimiento['estado'] as String
      : 'Pendiente';
  late final notes =
      TextEditingController(text: '${widget.procedimiento['notas'] ?? ''}');
  bool guardando = false;

  @override
  void dispose() {
    notes.dispose();
    super.dispose();
  }

  Future<void> guardar() async {
    setState(() => guardando = true);
    try {
      final respuesta = await K9Api.patch(
          'procedimientos/${widget.procedimiento['id_procedimiento']}',
          {'estado': status, 'notas': notes.text.trim().isEmpty ? null : notes.text.trim()});
      if (!mounted) return;
      showK9Message(context, respuesta['message']?.toString() ?? 'Servicio actualizado.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showK9Message(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.procedimiento;
    final mascota = p['mascota'] is Map ? p['mascota'] as Map : const {};
    final servicio = p['servicio'] is Map ? p['servicio'] as Map : const {};
    final hora = fmtHora(p['hora_inicio']);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            K9Header(
                title: 'Actualizar servicio',
                subtitle: '${mascota['nombre'] ?? ''} · ${servicio['nombre_servicio'] ?? ''}',
                showBack: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  K9Card(
                      child: Text(
                          '${servicio['nombre_servicio'] ?? ''}\n${mascota['nombre'] ?? ''} · ${rangoFechas(p)}${hora.isNotEmpty ? ' · $hora' : ''}')),
                  const SizedBox(height: 20),
                  const SectionTitle('Estado del servicio'),
                  Wrap(
                    spacing: 8,
                    children: estados
                        .map((s) => ChoiceChip(
                              label: Text(s),
                              selected: status == s,
                              onSelected: (_) => setState(() => status = s),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  const Text('Observaciones'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: notes,
                    maxLines: 4,
                    maxLength: 500,
                    decoration: const InputDecoration(
                        hintText: 'Escribe las observaciones...'),
                  ),
                  const SizedBox(height: 25),
                  K9Button(
                      text: guardando ? 'Guardando...' : 'Guardar actualización',
                      onPressed: guardando ? () {} : guardar),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Registrar novedad

class RegisterNewsScreen extends StatefulWidget {
  const RegisterNewsScreen({super.key});
  @override
  State<RegisterNewsScreen> createState() => _RegisterNewsScreenState();
}

class _RegisterNewsScreenState extends State<RegisterNewsScreen> {
  final titulo = TextEditingController();
  final descripcion = TextEditingController();
  int? idMascota;
  bool guardando = false;

  @override
  void dispose() {
    titulo.dispose();
    descripcion.dispose();
    super.dispose();
  }

  Future<void> publicar() async {
    if (idMascota == null || titulo.text.trim().isEmpty || descripcion.text.trim().isEmpty) {
      showK9Message(context, 'Selecciona la mascota y completa título y descripción.');
      return;
    }
    setState(() => guardando = true);
    try {
      final respuesta = await K9Api.post('novedades', {
        'id_mascota': idMascota,
        'tipo_novedad': titulo.text.trim(),
        'descripcion': descripcion.text.trim(),
      });
      if (!mounted) return;
      showK9Message(context, respuesta['message']?.toString() ?? 'Novedad publicada.');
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
              const K9Header(
                  title: 'Registrar novedad',
                  subtitle: 'Comparte cómo se encuentra la mascota.',
                  showBack: true),
              Expanded(
                child: K9Loader<List<Map<String, dynamic>>>(
                  load: () => K9Api.lista('mascotas'),
                  builder: (context, mascotas, reload) {
                    if (mascotas.isEmpty) {
                      return const Padding(
                          padding: EdgeInsets.all(20),
                          child: EmptyNote('No tienes mascotas asignadas para registrar novedades.'));
                    }
                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const Text('Mascota *'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: mascotas
                              .map((m) => ChoiceChip(
                                    label: Text('${m['nombre']} · ${m['raza']}'),
                                    selected: idMascota == m['id_mascota'],
                                    onSelected: (_) =>
                                        setState(() => idMascota = m['id_mascota'] as int),
                                  ))
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                        _campo('Título de la novedad *', titulo, 1, 100),
                        _campo('Descripción *', descripcion, 4, 1000),
                        const SizedBox(height: 20),
                        K9Button(
                            text: guardando ? 'Publicando...' : 'Publicar novedad',
                            onPressed: guardando ? () {} : publicar),
                      ],
                    );
                  },
                ),
              )
            ],
          ),
        ),
      );

  Widget _campo(String label, TextEditingController c, int lines, int max) => Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label),
          const SizedBox(height: 8),
          TextField(
              controller: c,
              maxLines: lines,
              maxLength: max,
              decoration: const InputDecoration(hintText: 'Escribe aquí', counterText: '')),
        ]),
      );
}
