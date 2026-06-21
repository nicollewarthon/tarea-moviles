import 'package:flutter/material.dart';

import '../../../../core/constants/app_routes.dart';
import '../../data/models/trabajador.dart';
import '../../data/services/firestore_service.dart';
import '../widgets/trabajadores_navigation_bar.dart';

/// Lista los trabajadores de Firestore y se actualiza ante cada cambio.
class ListadoTrabajadoresPage extends StatefulWidget {
  const ListadoTrabajadoresPage({super.key, this.trabajadoresStream});

  /// Flujo inyectable para pruebas. Si no se proporciona, usa Cloud Firestore.
  final Stream<List<Trabajador>>? trabajadoresStream;

  @override
  State<ListadoTrabajadoresPage> createState() =>
      _ListadoTrabajadoresPageState();
}

class _ListadoTrabajadoresPageState extends State<ListadoTrabajadoresPage> {
  FirestoreService? _firestoreService;

  Stream<List<Trabajador>> get _trabajadoresStream =>
      widget.trabajadoresStream ??
      (_firestoreService ??= FirestoreService()).observarTrabajadores();

  void _navegar(int index) {
    if (index == 1) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.registro);
  }

  String _formatearFecha(BuildContext context, DateTime? fecha) {
    if (fecha == null) return 'Pendiente de sincronización';

    final localizations = MaterialLocalizations.of(context);
    return '${localizations.formatMediumDate(fecha)} · '
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(fecha))}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trabajadores registrados')),
      bottomNavigationBar: TrabajadoresNavigationBar(
        selectedIndex: 1,
        onDestinationSelected: _navegar,
      ),
      body: StreamBuilder<List<Trabajador>>(
        stream: _trabajadoresStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _EstadoListado(
              icon: Icons.error_outline,
              mensaje: 'No se pudo cargar la información de trabajadores.',
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final trabajadores = snapshot.data ?? const <Trabajador>[];
          if (trabajadores.isEmpty) {
            return const _EstadoListado(
              icon: Icons.groups_outlined,
              mensaje: 'Aún no hay trabajadores registrados.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: trabajadores.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final trabajador = trabajadores[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trabajador.nombreCompleto,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        trabajador.cargo,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(),
                      ),
                      Wrap(
                        spacing: 24,
                        runSpacing: 16,
                        children: [
                          _DatoTrabajador(
                            etiqueta: 'Horas trabajadas',
                            valor: trabajador.horasTrabajadas.toStringAsFixed(
                              2,
                            ),
                          ),
                          _DatoTrabajador(
                            etiqueta: 'Pago por hora',
                            valor: trabajador.pagoPorHora.toStringAsFixed(2),
                          ),
                          _DatoTrabajador(
                            etiqueta: 'Sueldo calculado',
                            valor: trabajador.sueldo.toStringAsFixed(2),
                          ),
                          _DatoTrabajador(
                            etiqueta: 'Fecha de registro',
                            valor: _formatearFecha(
                              context,
                              trabajador.fechaRegistro,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _DatoTrabajador extends StatelessWidget {
  const _DatoTrabajador({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiqueta, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 3),
          Text(valor, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _EstadoListado extends StatelessWidget {
  const _EstadoListado({required this.icon, required this.mensaje});

  final IconData icon;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: 16),
            Text(mensaje, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
