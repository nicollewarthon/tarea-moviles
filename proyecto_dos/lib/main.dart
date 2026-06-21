import 'package:flutter/widgets.dart';

import 'core/app.dart';
import 'core/firebase/firebase_bootstrap.dart';

Future<void> main() async {
  await FirebaseBootstrap.initialize();
  runApp(const RegistroTrabajadoresApp());
}
