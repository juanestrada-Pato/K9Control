import 'package:flutter/material.dart';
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

class AdminSummaryTab extends StatelessWidget {
  const AdminSummaryTab({super.key});
  @override
  Widget build(BuildContext context) => ListView(
        children: [
          const K9Header(
              title: 'Hola, Andrés',
              subtitle: 'Vista general · Administrador',
              action: Icon(Icons.logout, color: Colors.white)),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Hoy · 13 noviembre de 2026')),
                const SizedBox(height: 14),
                const Row(children: [
                  Expanded(child: AdminStat(value: '120', label: 'Clientes')),
                  SizedBox(width: 10),
                  Expanded(child: AdminStat(value: '148', label: 'Mascotas')),
                ]),
                const SizedBox(height: 10),
                const Row(children: [
                  Expanded(
                      child: AdminStat(
                          value: '12',
                          label: 'Citas de hoy',
                          orange: true)),
                  SizedBox(width: 10),
                  Expanded(
                      child: AdminStat(
                          value: '18',
                          label: 'Servicios de hoy',
                          orange: true)),
                ]),
                const SizedBox(height: 24),
                const SectionTitle('Administración'),
                Row(
                  children: [
                    Expanded(
                        child: AdminQuickTile(
                            title: 'Clientes',
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AdminListScreen(
                                        title: 'Clientes',
                                        entries: [
                                          'Valentina Torres · 2 mascotas',
                                          'Daniel Gómez · 1 mascota',
                                          'Sofía Martínez · 1 mascota',
                                          'Carlos Ruiz · 3 mascotas'
                                        ]))))),
                    const SizedBox(width: 10),
                    Expanded(
                        child: AdminQuickTile(
                            title: 'Mascotas',
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AdminListScreen(
                                        title: 'Mascotas',
                                        entries: [
                                          'Bruno · Golden retriever',
                                          'Luna · Beagle',
                                          'Max · Labrador',
                                          'Nala · Mestiza'
                                        ]))))),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                        child: AdminQuickTile(
                            title: 'Servicios',
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AdminListScreen(
                                        title: 'Servicios',
                                        entries: [
                                          'Guardería de día · \$45.000',
                                          'Baño y cuidado · \$35.000',
                                          'Paseo guiado · \$15.000'
                                        ]))))),
                    const SizedBox(width: 10),
                    Expanded(
                        child: AdminQuickTile(
                            title: 'Especialistas',
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AdminListScreen(
                                        title: 'Especialistas',
                                        entries: [
                                          'Camila Rojas · Cuidado y bienestar',
                                          'Juan Pérez · Higiene y baño',
                                          'Laura Díaz · Paseos y actividad'
                                        ]))))),
                  ],
                ),
                const SizedBox(height: 20),
                const K9Card(
                    color: Color(0xFFFFF0E5),
                    child: Text(
                        'Operación de hoy\n18 de 24 cupos ocupados · 75%\n\n12 citas programadas')),
              ],
            ),
          )
        ],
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

class AdminManagementTab extends StatelessWidget {
  const AdminManagementTab({super.key});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          const K9Header(
              title: 'Gestión',
              subtitle: 'Organiza el cuidado de Perropolis Rey.'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SectionTitle('Todo bajo control'),
                const Text('Selecciona un módulo para administrarlo.'),
                const SizedBox(height: 15),
                ...[
                  ('Clientes', '120 cuentas registradas'),
                  ('Mascotas', '148 fichas de cuidado'),
                  ('Servicios', '3 servicios en el catálogo'),
                  ('Especialistas', '3 profesionales en el equipo'),
                  ('Citas', '12 programadas para hoy'),
                ].map((entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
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
                    )),
              ],
            ),
          )
        ],
      );
}

class AdminAgendaTab extends StatelessWidget {
  const AdminAgendaTab({super.key});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          const K9Header(
              title: 'Agenda',
              subtitle: 'Hoy · Viernes 13 de noviembre'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: const [
                SectionTitle('Próximas citas'),
                AgendaItem(time: '08:00', pet: 'Bruno', detail: 'Guardería de día · Camila Rojas'),
                AgendaItem(time: '10:00', pet: 'Luna', detail: 'Baño y cuidado · Juan Pérez'),
                AgendaItem(time: '11:00', pet: 'Max', detail: 'Paseo guiado · Laura Díaz'),
                AgendaItem(time: '14:00', pet: 'Nala', detail: 'Guardería de día · Camila Rojas'),
                SizedBox(height: 15),
                Text('Mostrando 4 de 12 citas de hoy.'),
              ],
            ),
          )
        ],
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

class AdminReportsTab extends StatelessWidget {
  const AdminReportsTab({super.key});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          const K9Header(
              title: 'Reportes',
              subtitle: 'Indicadores para tomar decisiones.'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const K9Card(child: Text('Esta semana · 7–13 nov. 2026')),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Expanded(child: AdminStat(value: '89', label: 'Servicios', orange: true)),
                    SizedBox(width: 8),
                    Expanded(child: AdminStat(value: '90%', label: 'Realizados')),
                    SizedBox(width: 8),
                    Expanded(child: AdminStat(value: '75%', label: 'Ocupación', orange: true)),
                  ],
                ),
                const SizedBox(height: 18),
                const K9Card(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Servicios por día',
                        style: TextStyle(
                            color: k9Blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 19)),
                    SizedBox(height: 15),
                    SizedBox(
                      height: 150,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          ReportBar(value: 8, day: 'S'),
                          ReportBar(value: 12, day: 'D'),
                          ReportBar(value: 10, day: 'L'),
                          ReportBar(value: 14, day: 'M', orange: true),
                          ReportBar(value: 11, day: 'M'),
                          ReportBar(value: 16, day: 'J', orange: true),
                          ReportBar(value: 18, day: 'V', orange: true),
                        ],
                      ),
                    )
                  ],
                )),
                const SizedBox(height: 15),
                const K9Card(
                    child: Text(
                        'Servicios más solicitados\n\nGuardería de día                     52\n\nBaño y cuidado                       24\n\nPaseo guiado                           13')),
              ],
            ),
          )
        ],
      );
}

class ReportBar extends StatelessWidget {
  final int value;
  final String day;
  final bool orange;
  const ReportBar(
      {super.key, required this.value, required this.day, this.orange = false});
  @override
  Widget build(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text('$value'),
          Container(
            width: 22,
            height: value * 5.5,
            decoration: BoxDecoration(
                color: orange ? k9Orange : k9Blue,
                borderRadius: BorderRadius.circular(5)),
          ),
          Text(day),
        ],
      );
}

class AdminListScreen extends StatelessWidget {
  final String title;
  final List<String> entries;
  const AdminListScreen(
      {super.key, required this.title, required this.entries});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              K9Header(
                  title: title,
                  subtitle: 'Información registrada',
                  showBack: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    TextField(
                        decoration: InputDecoration(
                            prefixIcon:
                                const Icon(Icons.search, color: k9Blue),
                            hintText: 'Buscar $title')),
                    const SizedBox(height: 15),
                    ...entries.map((e) => Padding(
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
              )
            ],
          ),
        ),
      );
}
