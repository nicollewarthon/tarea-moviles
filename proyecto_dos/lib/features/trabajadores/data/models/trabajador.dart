import 'package:cloud_firestore/cloud_firestore.dart';

/// Entidad de dominio persistida en la colección `trabajadores`.
class Trabajador {
  const Trabajador({
    this.id,
    required this.nombreCompleto,
    required this.cargo,
    required this.horasTrabajadas,
    required this.pagoPorHora,
    required this.sueldo,
    this.fechaRegistro,
  });

  final String? id;
  final String nombreCompleto;
  final String cargo;
  final double horasTrabajadas;
  final double pagoPorHora;
  final double sueldo;
  final DateTime? fechaRegistro;

  /// Construye un trabajador y calcula su sueldo a partir de sus valores base.
  factory Trabajador.crear({
    required String nombreCompleto,
    required String cargo,
    required double horasTrabajadas,
    required double pagoPorHora,
  }) {
    return Trabajador(
      nombreCompleto: nombreCompleto.trim(),
      cargo: cargo.trim(),
      horasTrabajadas: horasTrabajadas,
      pagoPorHora: pagoPorHora,
      sueldo: horasTrabajadas * pagoPorHora,
    );
  }

  factory Trabajador.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final fecha = data['fechaRegistro'];

    return Trabajador(
      id: doc.id,
      nombreCompleto: data['nombre'] as String,
      cargo: data['cargo'] as String,
      horasTrabajadas: (data['horasTrabajadas'] as num).toDouble(),
      pagoPorHora: (data['pagoPorHora'] as num).toDouble(),
      sueldo: (data['sueldoCalculado'] as num).toDouble(),
      fechaRegistro: fecha is Timestamp ? fecha.toDate() : null,
    );
  }

  /// Mapa listo para Firestore. La fecha la añade el servicio con hora de servidor.
  Map<String, dynamic> toFirestore() {
    return {
      'nombre': nombreCompleto,
      'cargo': cargo,
      'horasTrabajadas': horasTrabajadas,
      'pagoPorHora': pagoPorHora,
      'sueldoCalculado': sueldo,
    };
  }
}
