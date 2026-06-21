import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:registro_alumnos_firebase/models/alumno.dart';
import 'package:registro_alumnos_firebase/screens/listado_alumnos_page.dart';
import 'package:registro_alumnos_firebase/services/firestore_service.dart';

/// Pantalla que registra nuevos alumnos en Firestore.
class RegistroAlumnoPage extends StatefulWidget {
  const RegistroAlumnoPage({super.key, this.firestoreService});

  /// Permite inyectar un servicio alternativo para pruebas.
  final FirestoreService? firestoreService;

  @override
  State<RegistroAlumnoPage> createState() => _RegistroAlumnoPageState();
}

class _RegistroAlumnoPageState extends State<RegistroAlumnoPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _edadController = TextEditingController();
  final _correoController = TextEditingController();

  FirestoreService? _defaultFirestoreService;
  String? _gradoInstruccion;
  bool _guardando = false;

  static const _gradosInstruccion = <String>[
    'Primaria',
    'Secundaria',
    'Técnico',
    'Universitario',
    'Posgrado',
  ];

  FirestoreService get _firestoreService =>
      widget.firestoreService ??
      (_defaultFirestoreService ??= FirestoreService());

  @override
  void dispose() {
    _nombreController.dispose();
    _edadController.dispose();
    _correoController.dispose();
    super.dispose();
  }

  Future<void> _guardarAlumno() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }

    setState(() => _guardando = true);

    try {
      await _firestoreService.crearAlumno(
        Alumno(
          nombre: _nombreController.text.trim(),
          edad: int.parse(_edadController.text),
          correo: _correoController.text.trim(),
          gradoInstruccion: _gradoInstruccion!,
          fechaRegistro: DateTime.now(),
        ),
      );

      if (!mounted) return;

      _formKey.currentState!.reset();
      _nombreController.clear();
      _edadController.clear();
      _correoController.clear();
      setState(() => _gradoInstruccion = null);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alumno registrado correctamente.')),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo registrar el alumno. Inténtalo de nuevo.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  String? _validarObligatorio(String? value, String campo) {
    if (value == null || value.trim().isEmpty) {
      return '$campo es obligatorio.';
    }
    return null;
  }

  String? _validarEdad(String? value) {
    final obligatorio = _validarObligatorio(value, 'La edad');
    if (obligatorio != null) return obligatorio;

    final edad = int.tryParse(value!);
    if (edad == null) {
      return 'La edad debe contener solo números.';
    }
    if (edad <= 0) {
      return 'La edad debe ser mayor que cero.';
    }
    return null;
  }

  String? _validarCorreo(String? value) {
    final obligatorio = _validarObligatorio(value, 'El correo');
    if (obligatorio != null) return obligatorio;

    final correo = value!.trim();
    final esValido = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(correo);

    if (!esValido) {
      return 'Ingresa un correo válido.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de alumnos'),
        actions: [
          IconButton(
            tooltip: 'Ver alumnos registrados',
            icon: const Icon(Icons.list_alt),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ListadoAlumnosPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Datos del alumno',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) =>
                          _validarObligatorio(value, 'El nombre'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _edadController,
                      decoration: const InputDecoration(
                        labelText: 'Edad',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: _validarEdad,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _correoController,
                      decoration: const InputDecoration(
                        labelText: 'Correo',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: _validarCorreo,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _gradoInstruccion,
                      decoration: const InputDecoration(
                        labelText: 'Grado de instrucción',
                        border: OutlineInputBorder(),
                      ),
                      items: _gradosInstruccion
                          .map(
                            (grado) => DropdownMenuItem(
                              value: grado,
                              child: Text(grado),
                            ),
                          )
                          .toList(),
                      onChanged: _guardando
                          ? null
                          : (value) =>
                                setState(() => _gradoInstruccion = value),
                      validator: (value) =>
                          _validarObligatorio(value, 'El grado de instrucción'),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _guardando ? null : _guardarAlumno,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: _guardando
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Guardar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
