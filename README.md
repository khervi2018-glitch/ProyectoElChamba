<<<<<<< HEAD
# Sprint 1 – Base Flutter + Firebase (MVP)

Este paquete contiene la base para iniciar el desarrollo del aplicativo del Condominio Santa Rosa usando **Flutter + Firebase**.
Incluye:
- `pubspec.yaml` con dependencias mínimas
- `lib/` con `main.dart`, `app.dart`, `firebase_options.dart` (plantilla) y pantallas: *Splash*, *Login* y *Register*

## Pasos de instalación (local)

1. **Crear el proyecto Flutter (estructura de plataformas)**
   ```bash
   flutter create sprint1_base_app
   cd sprint1_base_app
   ```

2. **Copiar los archivos de este paquete**
   - Reemplaza el `pubspec.yaml` y la carpeta `lib/` del proyecto creado por los contenidos de este ZIP.

3. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

4. **Conectar Firebase**
   - **Opción recomendada**: usar `flutterfire` para configurar automáticamente:
     ```bash
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```
     Esto generará un `lib/firebase_options.dart` correcto para tus entornos. Puedes **reemplazar** el archivo de plantilla incluido.
   - **Opción manual**: edita `lib/firebase_options.dart` y reemplaza los valores `YOUR_*` con los datos de tu proyecto Firebase (Android/iOS/Web).
   - Recuerda también agregar `google-services.json` (Android) y `GoogleService-Info.plist` (iOS) según la documentación oficial de Firebase.

5. **Ejecutar**
   ```bash
   flutter run
   ```

## Siguientes Sprints (roadmap)
- **Sprint 2**: Autenticación con FirebaseAuth (email/contraseña) y perfiles básicos en Firestore.
- **Sprint 3**: Geolocalización y búsqueda.
- **Sprint 4**: Chat en tiempo real y calificaciones.
- **Sprint 5**: Pruebas, QA y preparación para despliegue.

> Nota: Este Sprint 1 solo inicializa Firebase y establece la navegación base de pantallas. Las funcionalidades están marcadas como `TODO:` para continuar en los siguientes sprints.
=======
# ProyectoElChamba
ElChamba
>>>>>>> 68e8e742964d79592469c24ae511875ae89cbbee
