import 'package:flutter_test/flutter_test.dart';
import 'package:registro_trabajadores_firebase/features/trabajadores/data/models/trabajador.dart';

void main() {
  group('Trabajador', () {
    test('calcula el sueldo con horas trabajadas por pago por hora', () {
      final trabajador = Trabajador.crear(
        nombreCompleto: ' Ana Pérez ',
        cargo: ' Analista ',
        horasTrabajadas: 160,
        pagoPorHora: 25.5,
      );

      expect(trabajador.nombreCompleto, 'Ana Pérez');
      expect(trabajador.cargo, 'Analista');
      expect(trabajador.sueldo, 4080);
      expect(trabajador.toFirestore(), {
        'nombre': 'Ana Pérez',
        'cargo': 'Analista',
        'horasTrabajadas': 160,
        'pagoPorHora': 25.5,
        'sueldoCalculado': 4080,
      });
    });
  });
}
