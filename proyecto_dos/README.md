# RegistroTrabajadoresFirebase

Aplicación Flutter para calcular y registrar trabajadores en Cloud Firestore.

## Dependencias

| Paquete | Uso |
|---|---|
| `firebase_core: ^4.11.0` | Inicializa Firebase antes de utilizar sus servicios. |
| `cloud_firestore: ^6.6.0` | Lee y escribe trabajadores, y expone el listado en tiempo real. |

## Configuración de Firebase requerida

No se incluyeron credenciales ni archivos de un proyecto Firebase en el repositorio. Antes de ejecutar la aplicación, crea o selecciona un proyecto en Firebase Console y vincúlalo desde la raíz del proyecto:

```powershell
dart pub global activate flutterfire_cli
flutterfire configure
```

Selecciona Android y el proyecto Firebase correspondiente. El comando añade `android/app/google-services.json` y genera `lib/firebase_options.dart`. La inicialización actual ya usa `DefaultFirebaseOptions.currentPlatform`, por lo que no requiere cambios manuales adicionales.

Después, habilita **Cloud Firestore** en Firebase Console y despliega las reglas versionadas:

```powershell
firebase deploy --only firestore:rules
```

Las reglas permiten lectura y creación sin autenticación, tal como requiere este alcance, pero validan campos y el cálculo de sueldo. En producción, los datos quedan expuestos públicamente sin autenticación; se debe incorporar una estrategia de autorización antes de publicar.

## Estructura

```text
lib/
├── main.dart
├── core/
│   ├── app.dart
│   ├── constants/
│   │   ├── app_routes.dart
│   │   └── firestore_collections.dart
│   └── firebase/firebase_bootstrap.dart
└── features/
    └── trabajadores/
        ├── data/
        │   ├── models/trabajador.dart
        │   └── services/firestore_service.dart
        └── presentation/
            ├── pages/
            │   ├── listado_trabajadores_page.dart
            │   └── registro_trabajador_page.dart
            └── widgets/trabajadores_navigation_bar.dart
test/
├── listado_trabajadores_page_test.dart
├── registro_trabajador_page_test.dart
└── trabajador_test.dart
firestore.rules
firebase.json
```

## Archivos principales

- `lib/main.dart`: punto de entrada; inicializa Firebase antes de levantar la aplicación.
- `lib/core/app.dart`: configuración visual global, rutas y pantalla inicial.
- `lib/core/constants/app_routes.dart`: centraliza las rutas de registro y listado.
- `lib/core/firebase/firebase_bootstrap.dart`: encapsula la inicialización única de Firebase.
- `lib/core/constants/firestore_collections.dart`: centraliza el nombre de la colección `trabajadores`.
- `lib/features/trabajadores/data/models/trabajador.dart`: modelo inmutable, conversión Firestore y regla `sueldo = horasTrabajadas × pagoPorHora`.
- `lib/features/trabajadores/data/services/firestore_service.dart`: registra trabajadores, asigna fecha del servidor y proporciona el `Stream` para el listado en tiempo real.
- `lib/features/trabajadores/presentation/pages/registro_trabajador_page.dart`: formulario con validaciones, cálculo visible del sueldo y guardado en Firestore.
- `lib/features/trabajadores/presentation/pages/listado_trabajadores_page.dart`: consume el `Stream` de Firestore con `StreamBuilder` y muestra todos los datos de cada trabajador en tiempo real.
- `lib/features/trabajadores/presentation/widgets/trabajadores_navigation_bar.dart`: barra inferior para navegar entre registro y listado.
- `firestore.rules`: permisos y validación del esquema directamente en Firestore.
- `firebase.json`: indica a Firebase CLI dónde se ubican las reglas.
- `test/trabajador_test.dart`: verifica el cálculo y normalización básica del modelo.
- `test/registro_trabajador_page_test.dart`: verifica el cálculo expuesto por el formulario.
- `test/listado_trabajadores_page_test.dart`: verifica la presentación de todos los datos recibidos en tiempo real.

## Esquema de Firestore

Colección: `trabajadores`

```text
nombre: string
cargo: string
horasTrabajadas: number
pagoPorHora: number
sueldoCalculado: number
fechaRegistro: timestamp (hora del servidor)
```

## Ejecutar la aplicación

1. Instala Flutter y confirma el entorno con `flutter doctor`.
2. Desde la raíz del proyecto, ejecuta `flutter pub get`.
3. Vincula la aplicación con tu proyecto Firebase mediante `flutterfire configure` y habilita Cloud Firestore, como se indica arriba.
4. Despliega las reglas con `firebase deploy --only firestore:rules`.
5. Con un emulador o dispositivo conectado, ejecuta `flutter run`.

Al guardar un trabajador, Firestore emite el cambio y el listado se actualiza automáticamente sin recargar la aplicación.
