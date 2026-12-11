import 'package:flutter/material.dart';
import '../services/k9_api.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'client_screens.dart';
import 'specialist_screens.dart';
import 'admin_screens.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/Background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Image.asset(
                    'assets/images/logo_k9.png',
                    height: 105,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Column(
                      children: [
                        Icon(Icons.pets, size: 75, color: k9Orange),
                        Text(
                          'K9 CONTROL',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            color: k9Blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: k9Blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Sistema de información para Perropolis Rey',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                ClipRRect(
                  child: Image.asset(
                    'assets/images/Bienvenida.png',
                    height: 135,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 220,
                      color: Colors.white12,
                      child: const Center(
                        child: Icon(Icons.pets, size: 105, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                K9Button(
                  text: 'Iniciar sesión',
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: k9Blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Cuidamos cada detalle de su bienestar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool obscure = true;
  bool loading = false;

  void login() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      showK9Message(context, 'Ingresa tu correo y contraseña.');
      return;
    }
    setState(() => loading = true);
    try {
      final usuario = await K9Api.login(email.text.trim(), password.text);
      if (!mounted) return;
      final roleName = (usuario['rol'] ?? '').toString().toLowerCase();
      final roleId = int.tryParse(usuario['id_rol'].toString()) ?? 0;
      final role = roleId == 1 || roleName == 'cliente'
          ? UserRole.cliente
          : roleId == 2 || roleName == 'administrador'
              ? UserRole.administrador
              : roleId == 3 || roleName == 'especialista'
                  ? UserRole.especialista
                  : null;
      if (role == null) {
        showK9Message(context, 'El usuario no tiene un rol válido en K9 Control.');
        return;
      }
      Widget destination;
      switch (role) {
        case UserRole.cliente:
          destination = const ClientDashboard();
          break;
        case UserRole.especialista:
          destination = const SpecialistDashboard();
          break;
        case UserRole.administrador:
          destination = const AdminDashboard();
          break;
      }
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => destination),
        (route) => false,
      );
    } catch (e) {
      if (mounted) showK9Message(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
          children: [
            const SizedBox(height: 25),
            Center(
              child: Image.asset('assets/images/logo_k9.png',
                  height: 90,
                  errorBuilder: (_, __, ___) => const Icon(Icons.pets,
                      color: k9Blue, size: 75)),
            ),
            const SizedBox(height: 35),
            const Text('Iniciar sesión',
                style: TextStyle(
                    color: k9Blue, fontSize: 29, fontWeight: FontWeight.bold)),
            const SizedBox(height: 7),
            const Text('Ingresa a tu cuenta para continuar.',
                style: TextStyle(fontSize: 16)),
            const SizedBox(height: 28),
            const Text('Usuario o correo electrónico',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 9),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.mail_outline, color: k9Blue),
                hintText: 'nombre@correo.com',
              ),
            ),
            const SizedBox(height: 20),
            const Text('Contraseña',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 9),
            TextField(
              controller: password,
              obscureText: obscure,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_outline, color: k9Blue),
                hintText: 'Contraseña',
                suffixIcon: IconButton(
                  onPressed: () => setState(() => obscure = !obscure),
                  icon: Icon(obscure ? Icons.visibility : Icons.visibility_off,
                      color: k9Blue),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pushNamed(context, '/forgot'),
                child: const Text('¿Olvidaste tu contraseña?'),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : login,
              child: Text(loading ? 'Ingresando...' : 'Iniciar sesión'),
            ),
            const SizedBox(height: 18),
            const Text('Acceso seguro a la información de tu mascota.',
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const K9Header(
                title: 'Recuperar acceso',
                subtitle: 'Estamos para ayudarte.',
                showBack: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(25),
                children: [
                  const SizedBox(height: 35),
                  const Text('¿Olvidaste tu contraseña?',
                      style: TextStyle(
                          color: k9Blue,
                          fontSize: 25,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 25),
                  const Text(
                      'Escribe el correo asociado a tu cuenta. Te enviaremos un enlace para restablecerla.',
                      style: TextStyle(fontSize: 17)),
                  const SizedBox(height: 35),
                  const Text('Correo electrónico'),
                  const SizedBox(height: 10),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.mail_outline, color: k9Blue),
                        hintText: 'nombre@correo.com'),
                  ),
                  const SizedBox(height: 30),
                  K9Button(
                    text: 'Enviar enlace',
                    onPressed: () {
                      if (controller.text.trim().isEmpty) {
                        showK9Message(context, 'Escribe tu correo electrónico.');
                      } else {
                        showK9Message(context,
                            'Si el correo está registrado, recibirás instrucciones.');
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  const K9Card(
                    child: Text(
                        'Revisa también tu correo no deseado. El enlace será personal y de un solo uso.'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Volver a iniciar sesión'),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
