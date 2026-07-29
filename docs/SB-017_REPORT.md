# SB-017 — Convocatorias

## Resumen

Se implementó el flujo de convocatorias por partido y plantel, desde la
selección de membresías activas hasta confirmación y bloqueo para Mesa.

## Arquitectura

- Domain: Convocation, ConvocationPlayer, ConvocationStatus y
  ConvocationRules.
- Data: repository, datasource en memoria y mock coherente.
- Presentation: AsyncNotifier, providers derivados, listado por partido y
  editor.

## Reglas

- una convocatoria por partido y plantel;
- partido cancelado o finalizado no admite altas;
- solo RosterMembership activas del plantel;
- sin duplicados y máximo predeterminado de 12;
- dorsal copiado desde RosterMembership;
- draft editable, confirmed restringida y locked inmutable;
- capitán perteneciente a la convocatoria;
- transiciones draft → confirmed → locked.

## Navegación

- `/partidos/:matchId/convocatorias`
- `/partidos/:matchId/convocatorias/:convocationId`

## UX

Incluye búsqueda, selección rápida, contador, limpieza, guardado, confirmación,
bloqueo, capitán, loading, empty, error y feedback mediante SnackBar.

## Tests

Se agregaron pruebas de duplicidad, elegibilidad, dorsal, inmutabilidad,
estados de partido, transiciones y capitán.

## Validación

```text
dart format .: ejecutado
flutter analyze: 0 errores, 0 warnings, 39 infos preexistentes
flutter test --reporter expanded: 43/43 aprobados
```

## Riesgos y deuda

- Persistencia únicamente en memoria.
- El cupo máximo debe pasar a configuración de competencia.
- La UI local deberá adaptarse al Design System DS-001 después de integrarlo.
- Mesa de Control aún no consume el snapshot bloqueado.
