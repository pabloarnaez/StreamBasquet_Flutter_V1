# SB-018 — Mesa de Control

## Resumen

Se implementó Mesa de Control como feature Clean Architecture, iniciada
exclusivamente desde dos convocatorias locked. La sesión conserva snapshots,
es única por partido y queda inmutable al finalizar.

## Implementación

- Dominio: sesión, equipos, jugadores, marcador, reloj, período, posesión y
  eventos.
- Infraestructura: datasource y repository en memoria con stream reactivo.
- Aplicación: controller Riverpod familiar por matchId, con serialización de
  acciones.
- UX: marcador/reloj, paneles, controles, log y adaptación mobile/desktop.
- Integración: ruta `/partidos/:matchId/mesa-control` y readiness en MatchDetail.

## Reglas

Convocatorias locked con timestamps; sin duplicados ni múltiples capitanes;
reloj no negativo; valores deportivos no negativos; eventos incrementales;
undo auditado; finished inmutable.

## Validación

- `dart format .`: 223 archivos, sin cambios.
- `dart format --set-exit-if-changed .`: aprobado.
- `flutter pub get`: aprobado, sin dependencias nuevas.
- `flutter analyze`: 0 errores, 0 warnings, 39 infos legacy.
- `flutter test --reporter expanded`: 90/90 aprobados, 0 skipped.
- Tests anteriores: 61/61 conservados.
- Tests SB-018: 29.
- Build web: no ejecutable; el repositorio no tiene plataforma `web/`.
- Build APK: no ejecutable; el repositorio no tiene plataforma `android/`.

## Deuda

Persistencia real, CI con builds, sincronización offline, sustituciones,
quintetos y publicación de eventos corresponden a sprints posteriores.

La inmutabilidad se aplica en dos límites: el servicio de dominio rechaza
operaciones sobre `finished` y el datasource rechaza cualquier sobrescritura
posterior. Una prueba adicional demuestra que el snapshot no cambia aunque se
modifique la lista fuente de la convocatoria.
