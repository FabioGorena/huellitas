@echo off
setlocal
cd /d "%~dp0"
echo Huellitas
echo 1. Abrir en Chrome con Firebase
echo 2. Crear APK con Firebase
echo 3. Ejecutar pruebas
choice /c 123 /n /m "Elige una opcion: "
if errorlevel 3 goto tests
if errorlevel 2 goto apk
if not exist firebase.web.local.json goto config
call flutter run -d chrome --dart-define-from-file=firebase.web.local.json
goto done
:apk
if not exist firebase.local.json goto config
call flutter build apk --release --dart-define-from-file=firebase.local.json
if errorlevel 1 goto done
explorer "build\app\outputs\flutter-apk"
goto done
:tests
call flutter test
goto done
:config
echo Consulta README.md para configurar Firebase.
:done
pause
