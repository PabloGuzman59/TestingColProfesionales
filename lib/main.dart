import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart'; // <-- AÑADIDO
import 'screens/auth/login.dart';
import 'screens/auth/cambiar_contrasena.dart' as cambiar_contrasena_module;
import 'screens/professional/auth/register_profesional.dart';
import 'screens/admin/dashboard/admin_dashboard.dart';
import 'screens/professional/dashboard/panel_profesional.dart';

void main() async { // <-- AÑADIDO async
  WidgetsFlutterBinding.ensureInitialized(); // <-- AÑADIDO
  await initializeDateFormatting('es', null); // <-- AÑADIDO: inicializa español
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Colegio de Profesionales',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF4A90E2),
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A90E2),
        ),
      ),
      home: const Login(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/panel_profesional':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (context) => PanelProfesional(
                profesionalId: args['profesionalId'],
              ),
            );
          case '/admin_dashboard':
            return MaterialPageRoute(
              builder: (context) => AdminDashboard(),
            );
          case '/register_profesional':
            return MaterialPageRoute(
              builder: (context) => const RegisterProfesional(),
            );
          case '/cambiar_contrasena':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (context) => cambiar_contrasena_module.CambiarContrasenaScreen(
                usuarioId: args['usuarioId'],
                esPrivilegido: args['esPrivilegido'] ?? false,
              ),
            );
          case '/login':
            return MaterialPageRoute(
              builder: (context) => const Login(),
            );
          default:
            return MaterialPageRoute(
              builder: (context) => const Login(),
            );
        }
      },
    );
  }
}