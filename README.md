# Huellitas

Agenda de salud para perros y gatos. Proyecto individual de Programación Móvil de Fabio Mateo Gorena Orellana.

Abre `Huellitas.cmd` en Windows para ejecutar la versión web, probar el proyecto o generar el APK conectado a Firebase. El menú utiliza los archivos de configuración local descritos más abajo.

## Recorrido de demostración de la versión 1.2

1. Inicia sesión o crea una cuenta con correo y contraseña. Para comprobar la nube, usa la compilación configurada con Firebase.
2. Registra una mascota con nombre, especie y una foto de prueba. Abre **Mascotas** y entra en su perfil.
3. En **Agregar cuidado**, registra una vacuna y una desparasitación. Elige la fecha de aplicación y una próxima dosis futura.
4. Vuelve a **Inicio** y selecciona **Próximos 7 días** para ver las dosis de hoy y los seis días siguientes. **Todos** recupera las fechas posteriores. Desde **Registrar cuidado** puedes elegir una mascota y añadir otra dosis. En **Mascotas**, la búsqueda filtra por nombre.
5. Abre Huellitas en otro dispositivo con la misma cuenta y comprueba que el carnet aparece. Accede con una segunda cuenta de prueba y verifica que sus mascotas son independientes.
6. En Android, activa los recordatorios con el icono de campana. **Probar aviso** envía una notificación de muestra después de conceder el permiso. La app programa el aviso dos días antes a las 09:00 del teléfono, o el día de la dosis si el aviso anterior ya pasó. Android puede ajustar la hora de entrega.
7. Reinicia la app y verifica la persistencia. Para comprobar la caché de Firestore, carga primero la agenda con conexión y luego vuelve a consultarla sin conexión.

El modo local permite recorrer la agenda con datos de prueba persistentes en el dispositivo. Para la Tarea 2, presenta el flujo con una cuenta y una escritura comprobada en Firestore.

## Preparación en Android

Necesitas Flutter con Dart 3.14, el SDK de Android y un JDK compatible con Gradle. Este proyecto usa las plataformas Android 34 y 35 para sus plugins y la plataforma solicitada por Flutter para la aplicación. En Windows se usó el JDK incluido en Android Studio. Ejecuta `flutter doctor -v` y `flutter pub get` desde el proyecto.

1. En Firebase Console, crea o selecciona el proyecto. Registra la app Android con el identificador `com.fabiogorena.huellitas`.
2. Activa **Authentication → Sign-in method → Email/Password**.
3. Crea la base de datos predeterminada de **Cloud Firestore** en modo producción. Publica el contenido de `firestore.rules` en la pestaña **Rules** o ejecuta `firebase deploy --only firestore:rules --project ID_DEL_PROYECTO`.
4. Guarda una copia de `firebase.example.json` como `firebase.local.json`. En el JSON descargado para la aplicación Android, ubica el cliente del paquete indicado y copia estos valores:

| Opción de compilación | Campo de la configuración |
| --- | --- |
| FIREBASE_API_KEY | client[].api_key[].current_key |
| FIREBASE_APP_ID | client[].client_info.mobilesdk_app_id |
| FIREBASE_PROJECT_ID | project_info.project_id |
| FIREBASE_MESSAGING_SENDER_ID | project_info.project_number |

La aplicación inicializa Firebase con esos valores en Dart.

```powershell
flutter run --dart-define-from-file=firebase.local.json
flutter analyze
flutter test
flutter build apk --release --dart-define-from-file=firebase.local.json
```

El APK de entrega queda en `build/app/outputs/flutter-apk/app-release.apk`. Para probar el modo local, ejecuta `flutter run` y selecciona **Probar sin cuenta**.

## Configuración y pruebas del proyecto

El proyecto Firebase de entrega es `huellitas-2a881`. Cloud Firestore usa la edición Standard en Santiago (`southamerica-west1`, plan Spark) y reglas de acceso por UID. La configuración local de Android quedó en `firebase.local.json` en la copia del Escritorio. La configuración para pruebas en navegador quedó en `firebase.web.local.json`. Para regenerarlas en otra instalación, consulta los pasos anteriores.

Flutter Analyze terminó sin incidencias y pasaron las ocho pruebas automatizadas. Las pruebas de interfaz cubren el acceso en escritorio y teléfono, el cambio de especie y la cancelación del selector. La prueba de agenda verifica búsqueda, filtro semanal y alta de cuidados desde Inicio. La prueba del canal Android comprueba la solicitud de un aviso a las 09:00 dos días antes de la dosis y la emisión de un aviso de muestra mediante un canal simulado. La comprobación directa de los servicios de Firebase confirmó el registro y acceso por contraseña, la escritura y lectura de una mascota y la denegación de lectura a otras cuentas y a visitantes anónimos. También se compiló la app web y se probó en el navegador el registro de cuenta, la creación de una mascota, el registro de una vacuna y la recuperación del próximo cuidado después de recargar la página. La prueba de notificaciones requiere una ejecución en Android.

## Arquitectura y alcance

- `lib/main.dart` contiene autenticación, agenda, perfiles y formularios.
- `lib/models.dart` define la mascota y los registros de salud.
- `lib/store.dart` encapsula Firestore y la persistencia del modo local. La app autenticada usa la caché persistente de Firestore en Android. El modo local usa SharedPreferences.
- Firestore guarda la agenda bajo `users/{uid}/pets/{petId}`. Los registros de salud se agrupan por mascota. Las reglas limitan lecturas y escrituras al UID autenticado.
- Las fotos se comprimen al seleccionar y tienen un límite de 300 KB. Se almacenan en el documento de la mascota para evitar depender de otro servicio. El historial está sujeto al tamaño máximo de documento de Firestore.
- `lib/reminders.dart` programa avisos locales en Android. La agenda sincroniza los avisos cuando cambia el carnet en el dispositivo.
- El alcance de entrega se concentra en el carnet y los recordatorios. El mapa de veterinarias sigue como mejora futura del planteamiento de Tarea 1.

## Evidencias y defensa

Consulta `ENTREGAS.md` para preparar las capturas, el PR, el cierre de Trello y la defensa técnica.

## Material de entrega

La carpeta local `entrega/` reúne la versión web compilada, el informe, los resultados de Firebase, el video del modo local, la presentación y el respaldo de Git. Para ejecutar la copia web en Windows, extráela y abre `Abrir.cmd` con Python 3 instalado.
