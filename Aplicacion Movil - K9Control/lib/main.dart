import 'package:flutter/material.dart';
import 'screens/auth_screens.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const K9ControlApp());
}

class K9ControlApp extends StatelessWidget {
  const K9ControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'K9 Control',
      debugShowCheckedModeBanner: false,
      theme: buildK9Theme(),
      home: const HomeScreen(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/forgot': (_) => const ForgotPasswordScreen(),
      },
    );
  }
}

