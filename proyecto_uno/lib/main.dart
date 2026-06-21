import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:registro_alumnos_firebase/screens/registro_alumno_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Usa la configuración nativa de Firebase de cada plataforma.
  // Antes de ejecutar la aplicación se deben agregar los archivos generados
  // para el proyecto de Firebase (por ejemplo, google-services.json en Android).
  await Firebase.initializeApp();
  runApp(const RegistroAlumnosFirebaseApp());
}

/// Punto de entrada de la aplicación.
class RegistroAlumnosFirebaseApp extends StatelessWidget {
  const RegistroAlumnosFirebaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registro de alumnos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const RegistroAlumnoPage(),
    );
  }
}
