import 'package:flutter/material.dart';
import 'package:registro_alumnos_firebase/models/alumno.dart';
import 'package:registro_alumnos_firebase/services/firestore_service.dart';

/// Muestra los alumnos registrados y se actualiza ante cambios en Firestore.
class ListadoAlumnosPage extends StatelessWidget {
  const ListadoAlumnosPage({super.key, this.firestoreService});

  /// Permite inyectar un servicio alternativo para pruebas.
  final FirestoreService? firestoreService;

  @override
  Widget build(BuildContext context) {
    final service = firestoreService ?? FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('Alumnos registrados')),
      body: StreamBuilder<List<Alumno>>(
        stream: service.escucharAlumnos(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No se pudieron cargar los alumnos.'),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final alumnos = snapshot.data ?? const <Alumno>[];
          if (alumnos.isEmpty) {
            return const Center(
              child: Text('Todavía no hay alumnos registrados.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: alumnos.length,
            itemBuilder: (context, index) {
              final alumno = alumnos[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        alumno.nombre,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      _DatoAlumno(
                        etiqueta: 'Edad',
                        valor: '${alumno.edad} años',
                      ),
                      _DatoAlumno(etiqueta: 'Correo', valor: alumno.correo),
                      _DatoAlumno(
                        etiqueta: 'Grado de instrucción',
                        valor: alumno.gradoInstruccion,
                      ),
                      _DatoAlumno(
                        etiqueta: 'Fecha de registro',
                        valor: _formatearFecha(context, alumno.fechaRegistro),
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

  String _formatearFecha(BuildContext context, DateTime fecha) {
    final localizations = MaterialLocalizations.of(context);
    final fechaFormateada = localizations.formatMediumDate(fecha);
    final horaFormateada = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(fecha),
    );
    return '$fechaFormateada, $horaFormateada';
  }
}

class _DatoAlumno extends StatelessWidget {
  const _DatoAlumno({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text('$etiqueta: $valor'),
    );
  }
}
