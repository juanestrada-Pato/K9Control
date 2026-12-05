import 'package:flutter/material.dart';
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

class ClientHomeTab extends StatelessWidget {
  const ClientHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const K9Header(
            title: 'Hola, Valentina',
            subtitle: 'Todo sobre su bienestar, en un lugar.',
            action: Icon(Icons.notifications_none, color: Colors.white)),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              K9Card(
                color: const Color(0xFFFFF0E5),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('BRUNO · HOY',
                              style: TextStyle(
                                  color: k9Blue, fontWeight: FontWeight.bold)),
                          SizedBox(height: 12),
                          Text('En buenas manos.',
                              style: TextStyle(
                                  color: k9Blue,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold)),
                          Chip(
                              label: Text('En proceso'),
                              avatar: Icon(Icons.circle,
                                  color: k9Orange, size: 10)),
                        ],
                      ),
                    ),
                    const PlaceholderPhoto(label: 'Foto de Bruno', height: 105),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              const Row(
                children: [
                  Expanded(child: StatCard(value: '2', label: 'Mascotas registradas')),
                  SizedBox(width: 12),
                  Expanded(
                      child: StatCard(
                          value: '1',
                          label: 'Cita próxima',
                          color: Color(0xFFFFE0C8))),
                ],
              ),
              const SizedBox(height: 25),
              const SectionTitle('¿Qué quieres hacer?'),
              Row(
                children: [
                  Expanded(
                    child: ActionTile(
                      icon: Icons.calendar_month,
                      title: 'Agendar cita',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AppointmentScreen())),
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
                              builder: (_) => const TrackingScreen())),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              const SectionTitle('Notificaciones recientes'),
              const K9Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('●  Bruno llegó con energía',
                        style: TextStyle(
                            color: k9Blue, fontWeight: FontWeight.bold)),
                    SizedBox(height: 12),
                    Text('Se integró al grupo y disfruta su mañana en la guardería.'),
                    SizedBox(height: 10),
                    Text('Hoy · 08:00  /  Ver novedad'),
                  ],
                ),
              )
            ],
          ),
        )
      ],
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

class PetsTab extends StatelessWidget {
  const PetsTab({super.key});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          const K9Header(
              title: 'Mis mascotas',
              subtitle: '2 compañeros, todo su cuidado.',
              action: Icon(Icons.notifications_none, color: Colors.white)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const TextField(
                  decoration: InputDecoration(
                      prefixIcon: Icon(Icons.search, color: k9Blue),
                      hintText: 'Buscar por nombre'),
                ),
                const SizedBox(height: 18),
                const PetCard(name: 'Bruno', detail: 'Golden retriever · 3 años',
                    status: 'En guardería'),
                const PetCard(name: 'Luna', detail: 'Beagle · 2 años', status: 'En casa'),
                const SizedBox(height: 15),
                const K9Card(
                    child: Text(
                        'Sus cuidados, siempre al día\nActualiza precauciones y necesidades.')),
                const SizedBox(height: 18),
                K9Button(
                  text: 'Registrar mascota',
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const PetFormScreen())),
                ),
              ],
            ),
          )
        ],
      );
}

class PetCard extends StatelessWidget {
  final String name, detail, status;
  const PetCard(
      {super.key,
      required this.name,
      required this.detail,
      required this.status});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: InkWell(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => PetDetailScreen(name: name))),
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
  final String name;
  const PetDetailScreen({super.key, required this.name});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              K9Header(
                  title: 'Ficha de $name',
                  subtitle: 'Información y cuidados especiales.',
                  showBack: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Row(
                      children: [
                        PlaceholderPhoto(label: 'Foto mascota', height: 110),
                        SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Golden retriever',
                                  style: TextStyle(
                                      color: k9Blue,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20)),
                              Text('En guardería'),
                            ],
                          ),
                        )
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Row(
                      children: [
                        Expanded(child: StatCard(value: '3 años', label: 'Edad')),
                        SizedBox(width: 8),
                        Expanded(child: StatCard(value: '28 kg', label: 'Peso')),
                        SizedBox(width: 8),
                        Expanded(child: StatCard(value: 'Macho', label: 'Sexo')),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const K9Card(
                        child: Text(
                            'Precauciones\nAlergia al pollo. No ofrecer premios ni alimentos sin autorización.')),
                    const SizedBox(height: 15),
                    const K9Card(
                        child: Text(
                            'Necesidades especiales\nAgua disponible y pausas de descanso. Socialización con supervisión.')),
                    const SizedBox(height: 15),
                    K9Button(
                        text: 'Actualizar información',
                        secondary: true,
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PetFormScreen()))),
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

class PetFormScreen extends StatelessWidget {
  const PetFormScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const K9Header(
                  title: 'Registrar mascota',
                  subtitle: 'Completa su información de cuidado.',
                  showBack: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const PlaceholderPhoto(label: 'Añadir fotografía', height: 90),
                    const SizedBox(height: 15),
                    const FormFieldBox(label: 'Nombre *', hint: 'Nombre de tu mascota'),
                    const FormFieldBox(label: 'Raza *', hint: 'Selecciona la raza'),
                    const FormFieldBox(label: 'Edad *', hint: 'Años'),
                    const FormFieldBox(label: 'Sexo *', hint: 'Selecciona'),
                    const FormFieldBox(
                        label: 'Precauciones y necesidades',
                        hint: 'Alergias, medicación o cuidados',
                        lines: 3),
                    K9Button(
                        text: 'Guardar mascota',
                        onPressed: () {
                          showK9Message(context, 'Formulario de demostración.');
                          Navigator.pop(context);
                        }),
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
  const FormFieldBox(
      {super.key, required this.label, required this.hint, this.lines = 1});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          TextField(
            maxLines: lines,
            decoration: InputDecoration(hintText: hint),
          )
        ]),
      );
}

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          const K9Header(
              title: 'Servicios',
              subtitle: 'Cuidado pensado para cada mascota.',
              action: Icon(Icons.notifications_none, color: Colors.white)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SectionTitle('Nuestros servicios'),
                serviceCard('Guardería de día', 'Juego, compañía y cuidado de 08:00 a 17:00.', '\$45.000 / día'),
                serviceCard('Baño y cuidado', 'Limpieza y secado con productos para su piel.', '\$35.000 / sesión'),
                serviceCard('Paseo guiado', 'Actividad al aire libre con acompañamiento · 30 min.', '\$15.000 / paseo'),
                const SizedBox(height: 20),
                K9Button(
                    text: 'Programar una cita',
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const AppointmentScreen())))
              ],
            ),
          )
        ],
      );
}

Widget serviceCard(String title, String description, String price) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: K9Card(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: k9Blue,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 7),
                  Text(description),
                  const SizedBox(height: 9),
                  Text(price,
                      style: const TextStyle(
                          color: k9Blue, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const PlaceholderPhoto(label: 'Imagen servicio'),
          ],
        ),
      ),
    );

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});
  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  String date = '14';
  String hour = '08:00';
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const K9Header(
                  title: 'Agendar cita',
                  subtitle: 'Elige cuándo cuidamos de Bruno.',
                  showBack: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const K9Card(
                        child: Row(children: [
                      PlaceholderPhoto(label: 'Foto', height: 60),
                      SizedBox(width: 12),
                      Expanded(
                          child: Text('Bruno\nGuardería de día · \$45.000 COP',
                              style: TextStyle(
                                  color: k9Blue, fontWeight: FontWeight.bold)))
                    ])),
                    const SizedBox(height: 20),
                    const SectionTitle('Noviembre de 2026'),
                    const Text('Selecciona una fecha disponible'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: ['13', '14', '15', '16', '17']
                          .map((d) => ChoiceChip(
                                label: Text(d),
                                selected: date == d,
                                onSelected: (_) => setState(() => date = d),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 22),
                    const SectionTitle('Horario de llegada'),
                    Wrap(
                      spacing: 8,
                      children: ['08:00', '10:00', '14:00']
                          .map((h) => ChoiceChip(
                                label: Text(h),
                                selected: hour == h,
                                onSelected: (_) => setState(() => hour = h),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                    K9Card(
                        child: Text(
                            'Tu selección\nSáb. $date nov. · $hour–17:00\nGuardería de día · Bruno\nTotal: \$45.000 COP',
                            style: const TextStyle(height: 1.7))),
                    const SizedBox(height: 20),
                    K9Button(
                        text: 'Confirmar cita',
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AppointmentConfirmedScreen()))),
                  ],
                ),
              )
            ],
          ),
        ),
      );
}

class AppointmentConfirmedScreen extends StatelessWidget {
  const AppointmentConfirmedScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const K9Header(
                  title: 'Cita confirmada',
                  subtitle: 'Todo listo para su próxima visita.',
                  showBack: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(22),
                  children: [
                    const Icon(Icons.check_circle, color: k9Blue, size: 90),
                    const Text('¡Te esperamos, Bruno!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: k9Blue,
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 22),
                    const K9Card(
                        child: Text(
                            'CITA #KC-0148\n\nConfirmada\n\nMascota: Bruno · Golden retriever\n\nServicio: Guardería de día\n\nFecha: 14 nov. 2026 · 08:00–17:00\n\nValor: \$45.000 COP')),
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

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const K9Header(
                  title: 'Seguimiento',
                  subtitle: 'Así va el día de Bruno.',
                  showBack: true),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    const K9Card(
                        child: Text('Bruno\nHoy, 13 nov. · Ingreso 08:00')),
                    const SizedBox(height: 18),
                    const Text('1 de 3 servicios activos realizados',
                        style: TextStyle(
                            color: k9Blue, fontWeight: FontWeight.bold)),
                    const LinearProgressIndicator(
                        value: 0.33, color: k9Orange, minHeight: 8),
                    const SizedBox(height: 18),
                    const K9Card(
                        child: Text(
                            'Guardería de día                 En proceso\nActualizado · 09:30\n\nBaño y cuidado                      Pendiente\nActualizado · 08:00\n\nPaseo guiado                         Realizado\nActualizado · 09:20\n\nConsulta veterinaria              Cancelado')),
                    const SizedBox(height: 18),
                    const K9Card(
                        child: Text(
                            'Camila Rojas · Especialista\n\nBruno está tranquilo e hidratado. Paseo completado; el baño sigue pendiente.')),
                  ],
                ),
              )
            ],
          ),
        ),
      );
}

class NewsTab extends StatelessWidget {
  const NewsTab({super.key});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          const K9Header(
              title: 'Novedades',
              subtitle: 'Cada detalle de su día, contigo.',
              action: Icon(Icons.notifications_none, color: Colors.white)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: const [
                K9Card(
                    child: Text(
                        '●  Bruno disfrutó su paseo\n13 nov. 2026 · 09:20 / Nueva\n\nCaminó durante 30 minutos y regresó tranquilo. Tomó agua al terminar.\n\nCamila Rojas · Especialista')),
                SizedBox(height: 15),
                K9Card(
                    child: Text(
                        'Bruno desayunó muy bien\n13 nov. 2026 · 08:30 / Consultada\n\nTerminó su porción habitual. Sin alimentos ni premios con pollo.')),
                SizedBox(height: 15),
                K9Card(child: Text('Bruno ya está con nosotros\n13 nov. · 08:00 / Consultada')),
              ],
            ),
          )
        ],
      );
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});
  @override
  Widget build(BuildContext context) => Column(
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
                const Text('Valentina Torres',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: k9Blue,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
                const Text('Cliente de Perropolis Rey',
                    textAlign: TextAlign.center),
                const SizedBox(height: 20),
                const K9Card(
                    child: Text(
                        'Datos de contacto\n\nCorreo electrónico\nvalentina.torres@correo.com\n\nTeléfono · +57 300 555 0124')),
                const SizedBox(height: 15),
                const K9Card(
                    child: Text(
                        'Cuenta verificada\nCliente · Miembro desde enero de 2026')),
                const SizedBox(height: 15),
                K9Button(
                    text: 'Editar información',
                    onPressed: () => showK9Message(
                        context, 'Edición de perfil pendiente de conectar.')),
                const SizedBox(height: 10),
                K9Button(
                    text: 'Cerrar sesión',
                    secondary: true,
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context, '/login', (route) => false)),
              ],
            ),
          )
        ],
      );
}
