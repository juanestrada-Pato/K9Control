import 'package:flutter/material.dart';
import '../services/k9_api.dart';
import '../widgets/common.dart';

const _cuentas = ['clientes', 'especialistas', 'administradores'];

class CrudScreen extends StatefulWidget {
  final String titulo, entidad;
  const CrudScreen({super.key, required this.titulo, required this.entidad});
  @override
  State<CrudScreen> createState() => _CrudScreenState();
}

class _CrudScreenState extends State<CrudScreen> {
  String buscar = '';
  int version = 0;

  Future<void> _abrir([Map<String, dynamic>? fila]) async {
    final ok = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => CrudForm(entidad: widget.entidad, titulo: widget.titulo, fila: fila)));
    if (ok == true && mounted) setState(() => version++);
  }

  Future<void> _borrar(Map<String, dynamic> fila, String accion) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(title: Text('¿$accion?'), content: Text('${fila['texto']}'), actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('No')),
              TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sí')),
            ]));
    if (ok != true) return;
    try {
      final r = await K9Api.delete('admin/${widget.entidad}/${fila['id']}');
      if (!mounted) return;
      showK9Message(context, '${r['message']}');
      setState(() => version++);
    } catch (e) {
      if (mounted) showK9Message(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton(onPressed: () => _abrir(), child: const Icon(Icons.add)),
        body: SafeArea(
          child: Column(children: [
            K9Header(title: widget.titulo, subtitle: 'Administración', showBack: true),
            Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                    onChanged: (v) => setState(() => buscar = v.toLowerCase()),
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Buscar'))),
            Expanded(
              child: K9Loader<Map<String, dynamic>>(
                key: ValueKey(version),
                load: () => K9Api.get('admin/${widget.entidad}'),
                builder: (context, r, reload) {
                  final filas = (r['data'] as List)
                      .map((e) => Map<String, dynamic>.from(e))
                      .where((f) => '${f['texto']}'.toLowerCase().contains(buscar))
                      .toList();
                  return RefreshIndicator(
                    onRefresh: reload,
                    child: ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 90), children: [
                      if (filas.isEmpty) const EmptyNote('No hay registros para mostrar.'),
                      ...filas.map((f) {
                        final accion = _cuentas.contains(widget.entidad)
                            ? (f['inactivo'] == true ? 'Activar' : 'Desactivar')
                            : (widget.entidad == 'citas' ? 'Cancelar cita' : 'Eliminar');
                        return Card(
                            child: ListTile(
                                title: Text('${f['texto']}'),
                                onTap: () => _abrir(f),
                                trailing: widget.entidad == 'novedades'
                                    ? const Icon(Icons.edit)
                                    : PopupMenuButton<String>(
                                        onSelected: (v) => v == 'Editar' ? _abrir(f) : _borrar(f, accion),
                                        itemBuilder: (_) => ['Editar', accion]
                                            .map((o) => PopupMenuItem(value: o, child: Text(o)))
                                            .toList())));
                      }),
                    ]),
                  );
                },
              ),
            ),
          ]),
        ),
      );
}

class CrudForm extends StatefulWidget {
  final String entidad, titulo;
  final Map<String, dynamic>? fila;
  const CrudForm({super.key, required this.entidad, required this.titulo, this.fila});
  @override
  State<CrudForm> createState() => _CrudFormState();
}

class _CrudFormState extends State<CrudForm> {
  late final Map<String, dynamic> datos = Map<String, dynamic>.from(widget.fila?['valores'] ?? {});
  bool guardando = false;

  Future<void> _guardar() async {
    setState(() => guardando = true);
    try {
      final base = 'admin/${widget.entidad}';
      widget.fila == null
          ? await K9Api.post(base, datos)
          : await K9Api.put('$base/${widget.fila!['id']}', datos);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => guardando = false);
      showK9Message(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Widget _campo(Map<String, dynamic> c) {
    final nombre = '${c['nombre']}';
    final deco = InputDecoration(labelText: '${c['etiqueta']}');
    if (c['tipo'] == 'select') {
      final opciones = (c['opciones'] as List);
      final actual = '${datos[nombre] ?? ''}';
      return DropdownButtonFormField<String>(
          isExpanded: true,
          decoration: deco,
          value: opciones.any((o) => o['valor'] == actual) ? actual : null,
          items: opciones
              .map((o) => DropdownMenuItem<String>(value: '${o['valor']}', child: Text('${o['texto']}')))
              .toList(),
          onChanged: (v) => datos[nombre] = v);
    }
    return TextFormField(
        decoration: deco,
        initialValue: '${datos[nombre] ?? ''}',
        obscureText: c['tipo'] == 'password',
        maxLines: c['tipo'] == 'textarea' ? 3 : 1,
        keyboardType: c['tipo'] == 'number'
            ? TextInputType.number
            : (c['tipo'] == 'email' ? TextInputType.emailAddress : null),
        onChanged: (v) => datos[nombre] = v);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('${widget.fila == null ? 'Nuevo' : 'Editar'} · ${widget.titulo}')),
        body: K9Loader<Map<String, dynamic>>(
          load: () => K9Api.get('admin/${widget.entidad}?id=${widget.fila?['id'] ?? ''}'),
          builder: (context, r, reload) => SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              ...(r['campos'] as List).map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 12), child: _campo(Map<String, dynamic>.from(c)))),
              FilledButton(onPressed: guardando ? null : _guardar, child: const Text('Guardar')),
            ]),
          ),
        ),
      );
}
