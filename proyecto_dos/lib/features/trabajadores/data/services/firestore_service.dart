import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../models/trabajador.dart';

/// Punto único de acceso a la colección de trabajadores en Cloud Firestore.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _trabajadores =>
      _firestore.collection(FirestoreCollections.trabajadores);

  /// Crea el registro con sueldo calculado y fecha generada por el servidor.
  Future<DocumentReference<Map<String, dynamic>>> registrarTrabajador({
    required String nombreCompleto,
    required String cargo,
    required double horasTrabajadas,
    required double pagoPorHora,
  }) {
    final trabajador = Trabajador.crear(
      nombreCompleto: nombreCompleto,
      cargo: cargo,
      horasTrabajadas: horasTrabajadas,
      pagoPorHora: pagoPorHora,
    );

    return _trabajadores.add({
      ...trabajador.toFirestore(),
      'fechaRegistro': FieldValue.serverTimestamp(),
    });
  }

  /// Emite el listado completo ante cada cambio remoto o local de Firestore.
  Stream<List<Trabajador>> observarTrabajadores() {
    return _trabajadores
        .orderBy('fechaRegistro', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(Trabajador.fromFirestore)
              .toList(growable: false),
        );
  }
}
