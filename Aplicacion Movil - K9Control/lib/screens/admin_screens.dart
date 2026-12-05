import 'package:flutter/material.dart';
import '../services/k9_api.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      const AdminSummaryTab(),
      const AdminManagementTab(),
      const AdminAgendaTab(),
      const AdminReportsTab(),
    ];
    return Scaffold(
      body: SafeArea(child: pages[index]),
      bottomNavigationBar: BottomNav(
        selected: index,
        items: const [
          (label: 'Resumen', icon: Icons.home_outlined),
          (label: 'Gestión', icon: Icons.grid_view),
          (label: 'Agenda', icon: Icons.calendar_month),
          (label: 'Reportes', icon: Icons.bar_chart),
        ],
        onTap: (value) => setState(() => index = value),
      ),
    );
  }
}

// ---------------------------------------------------------------- Listados (carga desde la API)

Future<List<String>> _listaClientes() async {
  final datos = await K9Api.lista('usuarios?rol=1');
  return datos.map((u) {
    final n = (u['mascotas_count'] ?? 0) as num;
    return '${nombreDe(u)} · $n ${n == 1 ? 'mascota' : 'mascotas'}';
  }).toList();
}

Future<List<String>> _listaMascotas() async {
  final datos = await K9Api.lista('mascotas');
  return datos.map((m) => '${m['nombre']} · ${m['raza']} · ${nombreDe(m['usuario'])}').toList();
}

Future<List<String>> _listaServicios() async {
  final datos = await K9Api.lista('servicios');
  return datos.map((s) => '${s['nombre_servicio']}').toList();
}

Future<List<String>> _listaEspecialistas() async {
  final datos = await K9Api.lista('usuarios?rol=3');
  return datos.map((u) => '${nombreDe(u)} · ${u['correo'] ?? ''}').toList();
}

void _abrirListado(BuildContext context, String titulo) {
  final cargas = <String, Future<List<String>> Function()>{
    'Clientes': _listaClientes,
    'Mascotas': _listaMascotas,
    'Servicios': _listaServicios,
    'Especialistas': _listaEspecialistas,
  };
  final carga = cargas[titulo];
  if (carga == null) return;
  Navigator.push(context,
      MaterialPageRoute(builder: (_) => AdminListScreen(title: titulo, load: carga)));
}

// ---------------------------------------------------------------- Resumen

Future<Map<String, dynamic>> _cargarResumen() async {
  final r = await Future.wait<Object?>([
    K9Api.usuarioGuardado(),
    K9Api.get('resumen'),
  ]);
  return {'usuario': r[0], 'resumen': r[1]};
}

class AdminSummaryTab extends StatelessWidget {
  const AdminSummaryTab({super.key});
  @override
  Widget build(BuildContext context) => K9Loader<Map<String, dynamic>>(
        load: _cargarResumen,
        builder: (context, data, reload) {
          final usuario = data['usuario'] as Map<String, dynamic>?;
          final r = data['resumen'] as Map<String, dynamic>;
          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(
              children: [
                K9Header(
                    title: 'Hola, ${usuario?['nombre'] ?? ''}',
                    subtitle: 'Vista general · Administrador',
                    action: IconButton(
                        onPressed: () => cerrarSesion(context),
                        icon: const Icon(Icons.logout, color: Colors.white))),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Align(
                          alignment: Alignment.centerLeft,
                          child: Text('Hoy · ${fechaLarga(DateTime.now())}')),
                      const SizedBox(height: 14),
                      Row(children: [
                        Expanded(child: AdminStat(value: '${r['clientes']}', label: 'Clientes')),
                        const SizedBox(width: 10),
                        Expanded(child: AdminStat(value: '${r['mascotas']}', label: 'Mascotas')),
                      ]),
                      const SizedBox(height: 10),
                      Row(children: [
                        Expanded(
                            child: AdminStat(
                                value: '${r['servicios_hoy']}',
                                label: 'Servicios de hoy',
                                orange: true)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: AdminStat(
                                value: '${r['en_proceso']}',
                                label: 'En proceso',
                                orange: true)),
                      ]),
                      const SizedBox(height: 24),
                      const Align(
                          alignment: Alignment.centerLeft,
                          child: SectionTitle('Administración')),
                      Row(
                        children: [
                          Expanded(
                              child: AdminQuickTile(
                                  title: 'Clientes',
                                  onTap: () => _abrirListado(context, 'Clientes'))),
                          const SizedBox(width: 10),
                          Expanded(
                              child: AdminQuickTile(
                                  title: 'Mascotas',
                                  onTap: () => _abrirListado(context, 'Mascotas'))),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                              child: AdminQuickTile(
                                  title: 'Servicios',
                                  onTap: () => _abrirListado(context, 'Servicios'))),
                          const SizedBox(width: 10),
                          Expanded(
                              child: AdminQuickTile(
                                  title: 'Especialistas',
                                  onTap: () => _abrirListado(context, 'Especialistas'))),
                        ],
                      ),
                      const SizedBox(height: 20),
                      K9Card(
                          color: const Color(0xFFFFF0E5),
                          child: Text(
                              'Operación de hoy\n${r['servicios_hoy']} servicios programados\n\n${r['en_proceso']} en proceso · ${r['pendientes']} pendientes')),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      );
}

class AdminStat extends StatelessWidget {
  final String value, label;
  final bool orange;
  const AdminStat(
      {super.key, required this.value, required this.label, this.orange = false});
  @override
  Widget build(BuildContext context) => K9Card(
        color: orange ? const Color(0xFFFFE0C8) : Colors.white,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value,
              style: const TextStyle(
                  color: k9Blue, fontSize: 28, fontWeight: FontWeight.bold)),
          Text(label),
        ]),
      );
}

class AdminQuickTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const AdminQuickTile({super.key, required this.title, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: K9Card(
          color: const Color(0xFFFFF0E5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.dashboard_customize, color: k9Blue, size: 25),
              const SizedBox(height: 10),
              Text(title,
                  style: const TextStyle(
                      color: k9Blue, fontWeight: FontWeight.bold)),
              const Text('Ver y administrar'),
            ],
          ),
        ),
      );
}

// ---------------------------------------------------------------- Gestión

class AdminManagementTab extends StatelessWidget {
  const AdminManagementTab({super.key});
  @override
  Widget build(BuildContext context) => K9Loader<Map<String, dynamic>>(
        load: () => K9Api.get('resumen'),
        builder: (context, r, reload) {
          final modulos = [
            ('Clientes', '${r['clientes']} cuentas registradas'),
            ('Mascotas', '${r['mascotas']} fichas de cuidado'),
            ('Servicios', '${r['servicios_catalogo']} servicios en el catálogo'),
            ('Especialistas', '${r['especialistas']} profesionales en el equipo'),
          ];
          return Column(
            children: [
              const K9Header(
                  title: 'Gestión',
                  subtitle: 'Organiza el cuidado de Perropolis Rey.'),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: reload,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const SectionTitle('Todo bajo control'),
                      const Text('Selecciona un módulo para administrarlo.'),
                      const SizedBox(height: 15),
                      ...modulos.map((entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              onTap: () => _abrirListado(context, entry.$1),
                              child: K9Card(
                                child: Row(
                                  children: [
                                    const CircleAvatar(
                                        backgroundColor: Color(0xFFFFD0AD),
                                        child: Icon(Icons.dashboard, color: k9Blue)),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(entry.$1,
                                              style: const TextStyle(
                                                  color: k9Blue,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18)),
                                          Text(entry.$2),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right, color: k9Blue),
                                  ],
                                ),
                              ),
                            ),
                          )),
                    ],
                  ),
                ),
              )
            ],
          );
        },
      );
}

// ---------------------------------------------------------------- Agenda

class AdminAgendaTab extends StatelessWidget {
  const AdminAgendaTab({super.key});
  @override
  Widget build(BuildContext context) => K9Loader<List<Map<String, dynamic>>>(
        load: () => K9Api.lista('procedimientos'),
        builder: (context, procs, reload) {
          final hoy = isoFecha(DateTime.now());
          final deHoy = procs
              .where((p) =>
                  p['estado'] != 'Cancelado' &&
                  soloFecha(p['fecha_inicio']).compareTo(hoy) <= 0 &&
                  soloFecha(p['fecha_fin']).compareTo(hoy) >= 0)
              .toList()
            ..sort((a, b) => fmtHora(a['hora_inicio']).compareTo(fmtHora(b['hora_inicio'])));
          return Column(
            children: [
              K9Header(
                  title: 'Agenda',
                  subtitle: 'Hoy · ${fechaLarga(DateTime.now())}'),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: reload,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const SectionTitle('Servicios de hoy'),
                      if (deHoy.isEmpty)
                        const EmptyNote('No hay servicios programados para hoy.'),
                      ...deHoy.map((p) {
                        final mascota = p['mascota'] is Map ? p['mascota'] as Map : const {};
                        final servicio = p['servicio'] is Map ? p['servicio'] as Map : const {};
                        final especialista = nombreDe(p['especialista']);
                        final hora = fmtHora(p['hora_inicio']);
                        return AgendaItem(
                            time: hora.isEmpty ? '--:--' : hora,
                            pet: '${mascota['nombre'] ?? ''}',
                            detail:
                                '${servicio['nombre_servicio'] ?? ''} · ${especialista.isEmpty ? 'Sin especialista' : especialista} · ${p['estado']}');
                      }),
                      const SizedBox(height: 15),
                      Text('Mostrando ${deHoy.length} ${deHoy.length == 1 ? 'servicio' : 'servicios'} de hoy.'),
                    ],
                  ),
                ),
              )
            ],
          );
        },
      );
}

class AgendaItem extends StatelessWidget {
  final String time, pet, detail;
  const AgendaItem(
      {super.key, required this.time, required this.pet, required this.detail});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: K9Card(
          child: Row(
            children: [
              const Icon(Icons.calendar_month, color: k9Blue, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$time · $pet',
                        style: const TextStyle(
                            color: k9Blue, fontWeight: FontWeight.bold)),
                    Text(detail),
                  ],
                ),
              )
            ],
          ),
        ),
      );
}

// ---------------------------------------------------------------- Reportes

class AdminReportsTab extends StatelessWidget {
  const AdminReportsTab({super.key});

  static const _letras = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) => K9Loader<Map<String, dynamic>>(
        load: () => K9Api.get('reportes'),
        builder: (context, r, reload) {
          final dias = (r['por_dia'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          final top = (r['servicios_mas_solicitados'] as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
          final maximo = dias.fold<int>(0, (m, d) => (d['total'] as int) > m ? d['total'] as int : m);
          return Column(
            children: [
              const K9Header(
                  title: 'Reportes',
                  subtitle: 'Indicadores para tomar decisiones.'),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: reload,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      K9Card(
                          child: Text(
                              'Últimos 7 días · ${fmtFecha(r['desde'])} – ${fmtFecha(r['hasta'])}')),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                              child: AdminStat(
                                  value: '${r['total_servicios']}',
                                  label: 'Servicios',
                                  orange: true)),
                          const SizedBox(width: 8),
                          Expanded(
                              child: AdminStat(
                                  value: '${r['porcentaje_realizados']}%',
                                  label: 'Realizados')),
                        ],
                      ),
                      const SizedBox(height: 18),
                      K9Card(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Servicios por día',
                              style: TextStyle(
                                  color: k9Blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 19)),
                          const SizedBox(height: 15),
                          SizedBox(
                            height: 160,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: dias.map((d) {
                                final total = d['total'] as int;
                                final fecha = DateTime.tryParse('${d['fecha']}');
                                return ReportBar(
                                    value: total,
                                    maxValue: maximo,
                                    day: fecha == null ? '' : _letras[fecha.weekday - 1],
                                    orange: maximo > 0 && total == maximo);
                              }).toList(),
                            ),
                          )
                        ],
                      )),
                      const SizedBox(height: 15),
                      K9Card(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Servicios más solicitados',
                              style: TextStyle(
                                  color: k9Blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 19)),
                          const SizedBox(height: 12),
                          if (top.isEmpty) const Text('Sin datos todavía.'),
                          ...top.map((s) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text('${s['nombre_servicio']}')),
                                    Text('${s['total']}',
                                        style: const TextStyle(
                                            color: k9Blue,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              )),
                        ],
                      )),
                    ],
                  ),
                ),
              )
            ],
          );
        },
      );
}

class ReportBar extends StatelessWidget {
  final int value, maxValue;
  final String day;
  final bool orange;
  const ReportBar(
      {super.key,
      required this.value,
      required this.maxValue,
      required this.day,
      this.orange = false});
  @override
  Widget build(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('$value'),
          Container(
            width: 22,
            height: maxValue == 0 ? 2 : (value / maxValue) * 110 + 2,
            decoration: BoxDecoration(
                color: orange ? k9Orange : k9Blue,
                borderRadius: BorderRadius.circular(5)),
          ),
          Text(day),
        ],
      );
}

// ---------------------------------------------------------------- Listado genérico

class AdminListScreen extends StatefulWidget {
  final String title;
  final Future<List<String>> Function() load;
  const AdminListScreen({super.key, required this.title, required this.load});
  @override
  State<AdminListScreen> createState() => _AdminListScreenState();
}

class _AdminListScreenState extends State<AdminListScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              K9Header(
                  title: widget.title,
                  subtitle: 'Información registrada',
                  showBack: true),
              Expanded(
                child: K9Loader<List<String>>(
                  load: widget.load,
                  builder: (context, entries, reload) {
                    final filtradas = entries
                        .where((e) => e.toLowerCase().contains(query.toLowerCase()))
                        .toList();
                    return RefreshIndicator(
                      onRefresh: reload,
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          TextField(
                              onChanged: (v) => setState(() => query = v),
                              decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.search, color: k9Blue),
                                  hintText: 'Buscar ${widget.title}')),
                          const SizedBox(height: 15),
                          if (filtradas.isEmpty)
                            const EmptyNote('No hay registros para mostrar.'),
                          ...filtradas.map((e) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: K9Card(
                                    child: Row(
                                  children: [
                                    const CircleAvatar(
                                        backgroundColor: Color(0xFFFFD0AD),
                                        child: Icon(Icons.person, color: k9Blue)),
                                    const SizedBox(width: 12),
                                    Expanded(child: Text(e)),
                                  ],
                                )),
                              )),
                          const SizedBox(height: 15),
                          K9Button(
                              text: 'Volver a gestión',
                              secondary: true,
                              onPressed: () => Navigator.pop(context)),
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
