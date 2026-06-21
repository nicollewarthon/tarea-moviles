import 'package:flutter_test/flutter_test.dart';
import 'package:registro_alumnos_firebase/main.dart';

void main() {
  testWidgets('mounts the root application', (WidgetTester tester) async {
    await tester.pumpWidget(const RegistroAlumnosFirebaseApp());
    expect(find.byType(RegistroAlumnosFirebaseApp), findsOneWidget);
  });
}
