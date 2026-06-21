import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registro_trabajadores_firebase/features/trabajadores/data/models/trabajador.dart';
import 'package:registro_trabajadores_firebase/features/trabajadores/presentation/pages/listado_trabajadores_page.dart';

void main() {
  testWidgets('muestra todos los datos de un trabajador recibido del stream', (
    tester,
  ) async {
    final trabajador = Trabajador(
      id: 'trabajador-1',
      nombreCompleto: 'Ana Pérez',
      cargo: 'Analista',
      horasTrabajadas: 160,
      pagoPorHora: 25.5,
      sueldo: 4080,
      fechaRegistro: DateTime(2026, 6, 21, 9, 30),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ListadoTrabajadoresPage(
          trabajadoresStream: Stream.value([trabajador]),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Ana Pérez'), findsOneWidget);
    expect(find.text('Analista'), findsOneWidget);
    expect(find.text('Horas trabajadas'), findsOneWidget);
    expect(find.text('160.00'), findsOneWidget);
    expect(find.text('Pago por hora'), findsOneWidget);
    expect(find.text('25.50'), findsOneWidget);
    expect(find.text('Sueldo calculado'), findsOneWidget);
    expect(find.text('4080.00'), findsOneWidget);
    expect(find.text('Fecha de registro'), findsOneWidget);
  });
}
