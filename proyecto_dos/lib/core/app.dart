import 'package:flutter/material.dart';

import 'constants/app_routes.dart';
import '../features/trabajadores/presentation/pages/listado_trabajadores_page.dart';
import '../features/trabajadores/presentation/pages/registro_trabajador_page.dart';

/// Raíz de la aplicación.
class RegistroTrabajadoresApp extends StatelessWidget {
  const RegistroTrabajadoresApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Registro de Trabajadores',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.registro,
      routes: {
        AppRoutes.registro: (_) => const RegistroTrabajadorPage(),
        AppRoutes.listado: (_) => const ListadoTrabajadoresPage(),
      },
    );
  }
}
