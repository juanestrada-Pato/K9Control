import 'package:flutter/material.dart';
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
            Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
          } else {
            setState(() => index = value);
          }
        },
      ),
    );
  }
}

class SpecialistHomeTab extends StatelessWidget {
  const SpecialistHomeTab({super.key});
  @override
  Widget build(BuildContext context) => ListView(
        children: [
          const K9Header(
              title: 'Hola, Camila',
              subtitle: 'Tu jornada · Especialista',
              action: Icon(Icons.notifications_none, color: Colors.white)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Row(
                  children: [
                    Expanded(child: StatSmall(value: '3', label: 'Asignadas')),
                    SizedBox(width: 8),
                    Expanded(child: StatSmall(value: '1', label: 'En proceso', orange: true)),
                    SizedBox(width: 8),
                    Expanded(child: StatSmall(value: '2', label: 'Pendientes')),
                  ],
                ),
                const SizedBox(height: 22),
                const SectionTitle('Mascotas asignadas'),
                const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Hoy, viernes 13 de noviembre')),
                const SizedBox(height: 12),
                K9Card(
                  color: const Color(0xFFFFF0E5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Bruno',
                          style: TextStyle(
                              color: k9Blue,
                              fontSize: 21,
                              fontWeight: FontWeight.bold)),
                      const Text('Valentina Torres · 08:00–17:00'),
                      const Text('Guardería de día · Alergia al pollo'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const SpecialistPetFile())),
                              child: const Text('Ver ficha'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const UpdateServiceScreen())),
                              child: const Text('Actualizar'),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const K9Card(child: Text('Luna\nGuardería de día · 10:00\nPendiente')),
                const SizedBox(height: 12),
                const K9Card(child: Text('Max\nGuardería de día · 11:00\nPendiente')),
                const SizedBox(height: 18),
                K9Button(
                    text: 'Registrar novedad',
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RegisterNewsScreen()))),
              ],
            ),
          )
        ],
      );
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

class AssignedPetsTab extends StatelessWidget {
  const AssignedPetsTab({super.key});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          const K9Header(
              title: 'Mascotas asignadas',
              subtitle: 'Consulta las fichas de cuidado.'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const K9Card(child: Text('Bruno · Golden retriever\nValentina Torres · 08:00–17:00')),
                const K9Card(child: Text('Luna · Beagle\nGuardería de día · 10:00')),
                const K9Card(child: Text('Max · Labrador\nGuardería de día · 11:00')),
              ],
            ),
          )
        ],
      );
}

class SpecialistNewsTab extends StatelessWidget {
  const SpecialistNewsTab({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const K9Header(
                  title: 'Novedades',
                  subtitle: 'Publicaciones para los propietarios.'),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: K9Button(
                        text: 'Registrar novedad',
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RegisterNewsScreen()))),
                  ),
                ),
              )
            ],
          ),
        ),
      );
}

class SpecialistPetFile extends StatelessWidget {
  const SpecialistPetFile({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const K9Header(
                  title: 'Ficha de Bruno',
                  subtitle: 'Ficha de cuidado · Asignada a Camila',
                  showBack: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: const [
                    PlaceholderPhoto(label: 'Foto de Bruno', height: 110),
                    SizedBox(height: 15),
                    Text('Bruno · Golden retriever',
                        style: TextStyle(
                            color: k9Blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 22)),
                    K9Card(
                        child: Text(
                            '3 años · 28 kg · Macho\n\nPrecauciones\nAlergia al pollo. No ofrecer premios ni alimentos sin autorización.')),
                    SizedBox(height: 15),
                    K9Card(
                        child: Text(
                            'Necesidades especiales\nAgua disponible y pausas de descanso. Socialización con supervisión.')),
                  ],
                ),
              )
            ],
          ),
        ),
      );
}

class UpdateServiceScreen extends StatefulWidget {
  const UpdateServiceScreen({super.key});
  @override
  State<UpdateServiceScreen> createState() => _UpdateServiceScreenState();
}

class _UpdateServiceScreenState extends State<UpdateServiceScreen> {
  String status = 'En proceso';
  final notes = TextEditingController();
  @override
  void dispose() {
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const K9Header(
                  title: 'Actualizar servicio',
                  subtitle: 'Bruno · Guardería de día',
                  showBack: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const K9Card(
                        child: Text('Guardería de día\nBruno · Hoy, 08:00–17:00')),
                    const SizedBox(height: 20),
                    const SectionTitle('Estado del servicio'),
                    Wrap(
                      spacing: 8,
                      children: ['Pendiente', 'En proceso', 'Realizado', 'Cancelado']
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
                      decoration: const InputDecoration(
                          hintText: 'Escribe las observaciones...'),
                    ),
                    const SizedBox(height: 25),
                    K9Button(
                        text: 'Guardar actualización',
                        onPressed: () {
                          showK9Message(context, 'Actualización de demostración guardada.');
                          Navigator.pop(context);
                        }),
                  ],
                ),
              )
            ],
          ),
        ),
      );
}

class RegisterNewsScreen extends StatelessWidget {
  const RegisterNewsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const K9Header(
                  title: 'Registrar novedad',
                  subtitle: 'Comparte cómo se encuentra Bruno.',
                  showBack: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text('Mascota'),
                    const SizedBox(height: 8),
                    const K9Card(child: Text('Bruno · Golden retriever')),
                    const SizedBox(height: 16),
                    const FormLine(label: 'Título de la novedad *'),
                    const FormLine(label: 'Descripción *', lines: 4),
                    const SizedBox(height: 12),
                    const K9Card(child: Text('Añadir fotografía · Opcional · JPG o PNG')),
                    const SizedBox(height: 20),
                    K9Button(
                        text: 'Publicar novedad',
                        onPressed: () {
                          showK9Message(context, 'Novedad de demostración publicada.');
                          Navigator.pop(context);
                        }),
                  ],
                ),
              )
            ],
          ),
        ),
      );
}

class FormLine extends StatelessWidget {
  final String label;
  final int lines;
  const FormLine({super.key, required this.label, this.lines = 1});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label),
          const SizedBox(height: 8),
          TextField(
              maxLines: lines,
              decoration: const InputDecoration(hintText: 'Escribe aquí')),
        ]),
      );
}
