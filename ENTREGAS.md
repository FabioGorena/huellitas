# Entregas de Huellitas

Proyecto individual · Fabio Mateo Gorena Orellana · Programación Móvil.

## Tarea 2 · Lunes 7 de diciembre de 2026

Reúne evidencias reales de estos puntos:

| Criterio | Evidencia |
| --- | --- |
| Flujo operativo | Video corto desde el acceso hasta el registro de una mascota y un cuidado |
| Autenticación | Cuenta de prueba iniciada y usuario correspondiente en Firebase Auth |
| Base en la nube | Documento de la mascota en Firestore y recuperación en una segunda instalación |
| Ramas y pull requests | URL del PR de implementación a develop y comparación de cambios |
| Contribución individual | Historial de commits verificables en GitHub |
| Seguimiento | Captura de Trello con las tarjetas y su estado conforme al avance real |

## Final · Miércoles 9 de diciembre de 2026 a las 10:15, hora de Bolivia

- Entregar el APK probado, los enlaces al repositorio y al tablero y la documentación final.
- Demostrar inicio de sesión, perfil con foto, vacuna, desparasitación, próximos cuidados, persistencia y notificación.
- En el tablero, mover a **Hecho** las tarjetas verificadas y adjuntar el PR o la evidencia. Pasar las mejoras futuras a su propia lista y conservar el enlace del tablero para evaluación.
- Fusionar el PR revisado según el flujo del repositorio y comprobar que la rama de entrega contiene la versión demostrada.

## Guion de defensa · 5 minutos

1. **Problema y público · 30 s.** El carnet en papel se puede perder. Huellitas organiza la salud de perros y gatos.
2. **Recorrido · 2 min.** Abre tu cuenta, registra a Luna, carga una vacuna futura y vuelve a la agenda. Muestra también una desparasitación. Cambia entre Todos y Próximos 7 días y usa Buscar mascota para abrir su carnet.
3. **Arquitectura · 1 min.** Explica Flutter, Firebase Auth, Firestore, reglas por UID, caché y notificaciones locales.
4. **Pruebas · 1 min.** Muestra la misma agenda en una segunda instalación, comprueba el aislamiento entre cuentas y presenta evidencia de un aviso en Android.
5. **Proceso · 30 s.** Enseña commits, rama, PR y tablero. Describe el trabajo que efectivamente hiciste y probaste.

## Matriz para registrar resultados

| Caso | Resultado esperado |
| --- | --- |
| Credenciales incorrectas | Mensaje visible y permanencia en la pantalla de acceso |
| Registro de mascota | La tarjeta aparece en Mascotas con la información ingresada |
| Reinicio | Se conservan los perfiles y su carnet |
| Acceso desde otro dispositivo | Se cargan datos de la misma cuenta |
| Acceso con otra cuenta | Se muestra una agenda independiente |
| Fecha de próxima dosis | Se exige una fecha igual o posterior a la aplicación |
| Cambio de fecha | Se actualiza la agenda y se reprograma el aviso |
| Eliminar un cuidado | Desaparece del carnet y de próximos cuidados |
| Eliminar una mascota | Desaparece el perfil con su historial |
| Permiso de notificación denegado | La agenda sigue disponible |

Registra fecha, dispositivo y resultado observado al ejecutar cada caso. Adjunta solo datos de prueba en capturas y videos.
