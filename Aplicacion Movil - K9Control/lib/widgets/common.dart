import 'package:flutter/material.dart';
import '../services/k9_api.dart';
import '../theme.dart';

enum UserRole { cliente, especialista, administrador }

class K9Header extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBack;
  final Widget? action;

  const K9Header({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBack = false,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: k9Blue,
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showBack)
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold)),
              ),
              if (action != null) action!,
            ],
          ),
          const SizedBox(height: 8),
          Text(subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 15)),
        ],
      ),
    );
  }
}

class K9Card extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;

  const K9Card({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(17),
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(17),
      ),
      child: child,
    );
  }
}

class K9Button extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool secondary;

  const K9Button({
    super.key,
    required this.text,
    required this.onPressed,
    this.secondary = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: secondary ? Colors.white : k9Orange,
          foregroundColor: secondary ? k9Blue : Colors.white,
        ),
        onPressed: onPressed,
        child: Text(text),
      ),
    );
  }
}

class PlaceholderPhoto extends StatelessWidget {
  final String label;
  final double height;

  const PlaceholderPhoto({super.key, this.label = 'Fotografía', this.height = 105});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: height,
      decoration: BoxDecoration(
        color: k9Background,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_outlined, color: k9Blue, size: 32),
          const SizedBox(height: 5),
          Text(label, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  final int selected;
  final List<({String label, IconData icon})> items;
  final ValueChanged<int> onTap;

  const BottomNav({
    super.key,
    required this.selected,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selected,
      onDestinationSelected: onTap,
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFEDEFF8),
      destinations: items
          .map((item) => NavigationDestination(
                icon: Icon(item.icon, color: k9Blue),
                label: item.label,
              ))
          .toList(),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text,
            style: const TextStyle(
                color: k9Blue, fontSize: 20, fontWeight: FontWeight.bold)),
      );
}

void showK9Message(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}

/// Convierte fechas de la API ("2026-11-13" o "2026-11-13T00:00:00.000000Z") a "13 nov. 2026".
String fmtFecha(dynamic value) {
  final raw = value?.toString() ?? '';
  if (raw.length < 10) return raw;
  final parts = raw.substring(0, 10).split('-');
  if (parts.length != 3) return raw;
  const meses = ['ene.', 'feb.', 'mar.', 'abr.', 'may.', 'jun.', 'jul.', 'ago.', 'sep.', 'oct.', 'nov.', 'dic.'];
  final mes = int.tryParse(parts[1]) ?? 0;
  if (mes < 1 || mes > 12) return raw;
  return '${int.tryParse(parts[2]) ?? parts[2]} ${meses[mes - 1]} ${parts[0]}';
}

/// "08:30:00" -> "08:30". Devuelve cadena vacía si no hay hora.
String fmtHora(dynamic value) {
  final raw = value?.toString() ?? '';
  return raw.length >= 5 ? raw.substring(0, 5) : raw;
}

/// Fecha en formato yyyy-MM-dd de un DateTime.
String isoFecha(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Fecha de la API (primeros 10 caracteres) para comparar o filtrar.
String soloFecha(dynamic value) {
  final raw = value?.toString() ?? '';
  return raw.length >= 10 ? raw.substring(0, 10) : raw;
}

/// Procedimientos que siguen vigentes (no realizados ni cancelados).
bool esActivo(Map<String, dynamic> p) =>
    p['estado'] == 'Pendiente' || p['estado'] == 'En Proceso';

/// Carga datos desde la API y muestra indicador de carga, error con reintento
/// o el contenido. `builder` recibe los datos y una función `reload` para refrescar.
class K9Loader<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;

  const K9Loader({super.key, required this.load, required this.builder});

  @override
  State<K9Loader<T>> createState() => _K9LoaderState<T>();
}

class _K9LoaderState<T> extends State<K9Loader<T>> {
  late Future<T> future = widget.load();

  Future<void> reload() async {
    final nuevo = widget.load();
    setState(() => future = nuevo);
    try {
      await nuevo;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
                child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(color: k9Orange)));
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, color: k9Blue, size: 50),
                    const SizedBox(height: 12),
                    Text(snapshot.error.toString().replaceFirst('Exception: ', ''),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 15),
                    K9Button(text: 'Reintentar', onPressed: reload),
                  ],
                ),
              ),
            );
          }
          return widget.builder(context, snapshot.data as T, reload);
        },
      );
}

/// Mensaje cuando una lista no tiene registros.
class EmptyNote extends StatelessWidget {
  final String text;
  const EmptyNote(this.text, {super.key});
  @override
  Widget build(BuildContext context) =>
      K9Card(child: Text(text, textAlign: TextAlign.center));
}

/// Cierra la sesión en la API y vuelve al login.
Future<void> cerrarSesion(BuildContext context) async {
  await K9Api.logout();
  if (context.mounted) {
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }
}

/// "viernes 13 de noviembre" para el DateTime recibido.
String fechaLarga(DateTime d) {
  const dias = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
  const meses = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
    'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
  ];
  return '${dias[d.weekday - 1]} ${d.day} de ${meses[d.month - 1]}';
}

/// Nombre y apellidos de un usuario de la API (o cadena vacía).
String nombreDe(dynamic usuario) {
  if (usuario is! Map) return '';
  return '${usuario['nombre'] ?? ''} ${usuario['apellidos'] ?? ''}'.trim();
}

/// Rango legible de un procedimiento: "13 nov. 2026" o "13 nov. 2026 – 17 nov. 2026".
String rangoFechas(Map<String, dynamic> p) {
  final ini = soloFecha(p['fecha_inicio']);
  final fin = soloFecha(p['fecha_fin']);
  return ini == fin ? fmtFecha(ini) : '${fmtFecha(ini)} – ${fmtFecha(fin)}';
}

/// Tarjeta de un procedimiento (servicio programado para una mascota).
class ProcedimientoCard extends StatelessWidget {
  final Map<String, dynamic> procedimiento;
  final bool mostrarDuenio;
  final List<Widget> acciones;

  const ProcedimientoCard({
    super.key,
    required this.procedimiento,
    this.mostrarDuenio = false,
    this.acciones = const [],
  });

  @override
  Widget build(BuildContext context) {
    final p = procedimiento;
    final mascota = p['mascota'] is Map ? p['mascota'] as Map : const {};
    final servicio = p['servicio'] is Map ? p['servicio'] as Map : const {};
    final hora = fmtHora(p['hora_inicio']);
    final notas = (p['notas'] ?? '').toString();
    final duenio = nombreDe(mascota['usuario']);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: K9Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('${servicio['nombre_servicio'] ?? 'Servicio'}',
                      style: const TextStyle(
                          color: k9Blue, fontWeight: FontWeight.bold, fontSize: 17)),
                ),
                Chip(
                    label: Text('${p['estado']}'),
                    avatar: const Icon(Icons.circle, color: k9Orange, size: 10)),
              ],
            ),
            Text('${mascota['nombre'] ?? ''}${mascota['raza'] != null ? ' · ${mascota['raza']}' : ''}'),
            if (mostrarDuenio && duenio.isNotEmpty) Text('Propietario: $duenio'),
            Text('${rangoFechas(p)}${hora.isNotEmpty ? ' · $hora' : ''}'),
            if (notas.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(notas, style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
            if (acciones.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(children: acciones),
            ],
          ],
        ),
      ),
    );
  }
}
