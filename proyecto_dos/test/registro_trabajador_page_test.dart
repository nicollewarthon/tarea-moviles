import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:registro_trabajadores_firebase/features/trabajadores/presentation/pages/registro_trabajador_page.dart';

void main() {
  testWidgets('calcula y muestra el sueldo ingresado', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegistroTrabajadorPage()));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombre completo'),
      'Ana Pérez',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Cargo'),
      'Analista',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Horas trabajadas'),
      '160',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Pago por hora'),
      '25.5',
    );
    await tester.tap(find.text('Calcular sueldo'));
    await tester.pump();

    expect(find.text('Sueldo calculado'), findsOneWidget);
    expect(find.text('4080.00'), findsOneWidget);
  });
}
