import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../../core/constants/app_routes.dart';
import '../../data/services/firestore_service.dart';
import '../widgets/trabajadores_navigation_bar.dart';

/// Pantalla para calcular y registrar un trabajador en Cloud Firestore.
class RegistroTrabajadorPage extends StatefulWidget {
  const RegistroTrabajadorPage({super.key, this.firestoreService});

  /// Permite inyectar el servicio en pruebas o implementaciones futuras.
  final FirestoreService? firestoreService;

  @override
  State<RegistroTrabajadorPage> createState() => _RegistroTrabajadorPageState();
}

class _RegistroTrabajadorPageState extends State<RegistroTrabajadorPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _cargoController = TextEditingController();
  final _horasController = TextEditingController();
  final _pagoController = TextEditingController();

  FirestoreService? _firestoreService;
  double? _sueldoCalculado;
  bool _guardando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _cargoController.dispose();
    _horasController.dispose();
    _pagoController.dispose();
    super.dispose();
  }

  double _valorNumerico(String valor) =>
      double.parse(valor.trim().replaceAll(',', '.'));

  String? _validarTextoObligatorio(String? valor, String etiqueta) {
    if (valor == null || valor.trim().isEmpty) {
      return '$etiqueta es obligatorio.';
    }
    return null;
  }

  String? _validarNumero(String? valor, String etiqueta) {
    if (valor == null || valor.trim().isEmpty) {
      return '$etiqueta es obligatorio.';
    }

    final numero = double.tryParse(valor.trim().replaceAll(',', '.'));
    if (numero == null) {
      return '$etiqueta debe ser un número válido.';
    }
    if (numero <= 0) {
      return '$etiqueta debe ser mayor que cero.';
    }
    return null;
  }

  bool _validarFormulario() => _formKey.currentState!.validate();

  void _calcularSueldo() {
    FocusScope.of(context).unfocus();
    if (!_validarFormulario()) return;

    setState(() {
      _sueldoCalculado =
          _valorNumerico(_horasController.text) *
          _valorNumerico(_pagoController.text);
    });
  }

  void _limpiarSueldoAlEditar(String _) {
    if (_sueldoCalculado != null) {
      setState(() => _sueldoCalculado = null);
    }
  }

  void _navegar(int index) {
    if (index == 0) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.listado);
  }

  Future<void> _guardarTrabajador() async {
    FocusScope.of(context).unfocus();
    if (!_validarFormulario()) return;

    final horasTrabajadas = _valorNumerico(_horasController.text);
    final pagoPorHora = _valorNumerico(_pagoController.text);
    final sueldo = horasTrabajadas * pagoPorHora;

    setState(() {
      _guardando = true;
      _sueldoCalculado = sueldo;
    });

    try {
      final service = _firestoreService ??=
          widget.firestoreService ?? FirestoreService();
      await service.registrarTrabajador(
        nombreCompleto: _nombreController.text,
        cargo: _cargoController.text,
        horasTrabajadas: horasTrabajadas,
        pagoPorHora: pagoPorHora,
      );

      if (!mounted) return;
      _formKey.currentState!.reset();
      _nombreController.clear();
      _cargoController.clear();
      _horasController.clear();
      _pagoController.clear();
      setState(() => _sueldoCalculado = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trabajador registrado correctamente.')),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo guardar: ${error.message ?? error.code}'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ocurrió un error al guardar el trabajador.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de trabajadores'),
        centerTitle: false,
      ),
      bottomNavigationBar: TrabajadoresNavigationBar(
        selectedIndex: 0,
        onDestinationSelected: _navegar,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Datos del trabajador',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Completa los datos para calcular y registrar el sueldo.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _nombreController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nombre completo',
                        border: OutlineInputBorder(),
                      ),
                      validator: (valor) =>
                          _validarTextoObligatorio(valor, 'El nombre completo'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cargoController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Cargo',
                        border: OutlineInputBorder(),
                      ),
                      validator: (valor) =>
                          _validarTextoObligatorio(valor, 'El cargo'),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _horasController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Horas trabajadas',
                        hintText: 'Ej.: 160',
                        border: OutlineInputBorder(),
                      ),
                      validator: (valor) =>
                          _validarNumero(valor, 'Las horas trabajadas'),
                      onChanged: _limpiarSueldoAlEditar,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pagoController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Pago por hora',
                        hintText: 'Ej.: 25.50',
                        border: OutlineInputBorder(),
                      ),
                      validator: (valor) =>
                          _validarNumero(valor, 'El pago por hora'),
                      onChanged: _limpiarSueldoAlEditar,
                    ),
                    if (_sueldoCalculado != null) ...[
                      const SizedBox(height: 24),
                      Card(
                        color: colorScheme.secondaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sueldo calculado',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _sueldoCalculado!.toStringAsFixed(2),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: colorScheme.onSecondaryContainer,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: _guardando ? null : _calcularSueldo,
                      icon: const Icon(Icons.calculate_outlined),
                      label: const Text('Calcular sueldo'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _guardando ? null : _guardarTrabajador,
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_guardando ? 'Guardando...' : 'Guardar'),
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
