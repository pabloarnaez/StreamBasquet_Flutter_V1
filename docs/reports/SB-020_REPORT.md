# SB-020 Report — Remote Sync

## Resumen

Se implementó una frontera de sincronización remota simulada para el feed
público de SB-019. Mantiene el feed local como fuente de verdad, conserva
operaciones offline, evita duplicados y detecta divergencias.

## Alcance técnico

- Dominio de sesión, envelope, operación, cursor, conflicto, ack y estados.
- Serialización canónica schema `v1`.
- Outbox, conflictos, conectividad y remoto en memoria.
- Repository con worker único, reconciliación, retry y cierre finished.
- Controller/proveedores Riverpod reactivos.
- Panel en Live Match y diagnóstico interno responsive.

## Reglas

Identidades y checksums son deterministas; los eventos se envían por secuencia;
la aceptación repetida es idempotente; gaps y divergencias bloquean el avance;
offline preserva outbox; finished no se cierra hasta confirmar todo. El módulo
jamás reconstruye jugadores desde roster vivo ni modifica Mesa de Control.

## Tests

Se cubren serialización, datasource remoto, outbox, repository, controller y
presentación. Se conservaron 127 tests anteriores y se agregaron 40: la suite
completa finalizó con 167/167 aprobados y 0 skipped.

## Validación

- `flutter pub get`: aprobado, sin dependencias nuevas.
- `dart format --set-exit-if-changed .`: 260 archivos, 0 cambios.
- `flutter analyze`: 0 errores, 0 warnings y 39 infos legacy documentadas.
- `flutter test --reporter expanded`: 167/167 aprobados.
- Plataformas `web/` y `android/`: ausentes; no se crearon plataformas ni se
  instalaron SDKs, según el alcance del sprint. Build web y APK no ejecutables.

## Deuda y riesgos

- Almacenamiento y transporte simulados en memoria.
- El checksum interno debe migrar a SHA-256 en backend.
- Seguridad, auth, persistencia durable y telemetría quedan para SB-021.

## Readiness

Los puertos separan dominio, transporte, persistencia, reloj y conectividad.
SB-021 puede sustituir adapters sin alterar el feed público ni su UI.
