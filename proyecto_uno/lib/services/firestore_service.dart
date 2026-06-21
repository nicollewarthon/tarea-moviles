import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:registro_alumnos_firebase/models/alumno.dart';

/// Centraliza todas las operaciones de Firestore para la colección `alumnos`.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const String _alumnosCollection = 'alumnos';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _alumnos =>
      _firestore.collection(_alumnosCollection);

  /// Guarda un alumno y devuelve el modelo con el id asignado por Firestore.
  Future<Alumno> crearAlumno(Alumno alumno) async {
    final document = await _alumnos.add(alumno.toMap());
    return alumno.copyWith(id: document.id);
  }

  /// Obtiene todos los alumnos, ordenados del registro más reciente al más antiguo.
  Future<List<Alumno>> obtenerAlumnos() async {
    final snapshot = await _alumnos
        .orderBy('fechaRegistro', descending: true)
        .get();

    return snapshot.docs.map(Alumno.fromDocument).toList();
  }

  /// Escucha los cambios en tiempo real de la colección de alumnos.
  Stream<List<Alumno>> escucharAlumnos() {
    return _alumnos
        .orderBy('fechaRegistro', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Alumno.fromDocument).toList());
  }

  /// Reemplaza los campos del alumno indicado por su id.
  Future<void> actualizarAlumno(Alumno alumno) async {
    final id = _requireId(alumno);
    await _alumnos.doc(id).update(alumno.toMap());
  }

  /// Elimina el documento del alumno indicado por su id.
  Future<void> eliminarAlumno(Alumno alumno) async {
    final id = _requireId(alumno);
    await _alumnos.doc(id).delete();
  }

  String _requireId(Alumno alumno) {
    final id = alumno.id;
    if (id == null || id.isEmpty) {
      throw ArgumentError('El alumno debe tener un id de Firestore.');
    }
    return id;
  }
}
