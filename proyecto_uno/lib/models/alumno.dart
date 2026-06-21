import 'package:cloud_firestore/cloud_firestore.dart';

/// Representa un alumno almacenado en la colección `alumnos` de Firestore.
class Alumno {
  const Alumno({
    this.id,
    required this.nombre,
    required this.edad,
    required this.correo,
    required this.gradoInstruccion,
    required this.fechaRegistro,
  });

  /// Identificador del documento de Firestore. Es nulo antes de guardarlo.
  final String? id;
  final String nombre;
  final int edad;
  final String correo;
  final String gradoInstruccion;
  final DateTime fechaRegistro;

  /// Convierte el modelo al formato que Firestore puede guardar.
  /// El id no se incluye porque pertenece al documento, no a sus campos.
  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'edad': edad,
      'correo': correo,
      'gradoInstruccion': gradoInstruccion,
      'fechaRegistro': Timestamp.fromDate(fechaRegistro),
    };
  }

  /// Crea un alumno a partir de los campos recibidos desde Firestore.
  factory Alumno.fromMap(Map<String, dynamic> map, {String? id}) {
    final dynamic fecha = map['fechaRegistro'];

    if (fecha is! Timestamp) {
      throw const FormatException(
        'El campo fechaRegistro debe ser un Timestamp de Firestore.',
      );
    }

    return Alumno(
      id: id,
      nombre: map['nombre'] as String,
      edad: map['edad'] as int,
      correo: map['correo'] as String,
      gradoInstruccion: map['gradoInstruccion'] as String,
      fechaRegistro: fecha.toDate(),
    );
  }

  /// Crea un alumno desde un documento tipado de la colección de Firestore.
  factory Alumno.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    if (data == null) {
      throw StateError('El documento ${document.id} no contiene datos.');
    }

    return Alumno.fromMap(data, id: document.id);
  }

  /// Devuelve una copia con los campos indicados modificados.
  Alumno copyWith({
    String? id,
    String? nombre,
    int? edad,
    String? correo,
    String? gradoInstruccion,
    DateTime? fechaRegistro,
  }) {
    return Alumno(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      edad: edad ?? this.edad,
      correo: correo ?? this.correo,
      gradoInstruccion: gradoInstruccion ?? this.gradoInstruccion,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }
}
