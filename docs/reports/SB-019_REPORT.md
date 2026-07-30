# SB-019 Report — Live Match Events

## Resumen

Se implementó una feature `live_match_events` separada en domain, data,
application y presentation. Proyecta sesiones SB-018 a un feed público
inmutable y de solo lectura.

## Arquitectura y reglas

- `LiveMatchProjector`: filtra y transforma `MatchEvent`.
- `PublicMatchSnapshot`: usa exclusivamente snapshots de SB-018.
- `LiveMatchMemoryDataSource`: deduplica, valida secuencia, entrega copias
  defensivas y cierra el feed tras finished.
- `LiveMatchRepository`: snapshot, eventos posteriores, stream y rebuild.
- `LiveMatchController`: initialize, rebuild, subscribe, refresh y reconnect.

`clockReset` y `sessionCreated` no se publican: su resultado queda reflejado en
el snapshot. Correcciones usan `correction`; undo usa `eventReverted`.

## UX y navegación

Ruta `/partidos/:matchId/en-vivo`, acceso desde MatchDetail y layout mobile /
desktop construido con DS-001. No se importan controllers ni métodos mutables
de la Mesa desde presentation.

## Tests

Se agregaron 18 tests para projector, secuencias, reconciliación, datasource,
controller, rutas, readonly y 320 px. La validación final exacta queda registrada
en el cierre del sprint.

Validación final: 114/114 tests aprobados, 0 skipped, `flutter analyze` con
0 errores, 0 warnings y 39 infos legacy ya documentados. Formato y
`git diff --check` correctos. Build web y APK no aplican porque esta copia del
repositorio no contiene directorios de plataforma `web/` ni `android/`.

## Deuda y riesgos

Persistencia, transporte remoto, serialización versionada, autorización y
reproducción incremental automática quedan para SB-020. En memoria, la
actualización se activa al inicializar, refrescar o reconstruir el feed.
