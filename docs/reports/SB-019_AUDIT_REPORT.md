# SB-019 Audit Report — Live Match Events

## Identificación

- Rama: `feature/sb-019-live-match-events`
- Base verificada: `be568f2`
- Commit funcional auditado: `0c45eba`
- Commit de corrección: `fix: address SB-019 audit findings` (HEAD de auditoría).

## Arquitectura

La feature mantiene separación real entre domain, data, application y
presentation. Domain no importa Flutter, BuildContext ni Widget. La pantalla
pública solo conoce providers y proyecciones de lectura; no importa ni expone
operaciones de `ControlTableController`.

## Proyección y secuencias

`MatchEvent` permanece autoritativo. El projector conserva identidad, secuencia,
fecha, período y reloj fuente. `sessionCreated` y `clockReset` se omiten
explícitamente; el snapshot refleja sus efectos. `publicSequence` se calcula de
forma compacta y estable sobre eventos publicables.

La auditoría endureció la validación para rechazar gaps, desorden, secuencias
duplicadas, IDs fuente duplicados y eventos pertenecientes a otro partido. Un
gap no reemplaza el feed válido y el controller expone `sequenceGap`; un rebuild
válido recupera el estado.

## Snapshot, finished y reconciliación

El snapshot contiene equipos, jugadores congelados, dorsales, marcador,
período, reloj, posesión, faltas, tiempos muertos, última secuencia y fecha de
generación. No consulta roster vivo. Las listas y payloads, incluidos valores
anidados, se congelan defensivamente.

`getEventsAfter` usa exclusivamente `sourceSequence`. Se verificaron los bordes
0, intermedio, última secuencia, secuencia futura, eventos omitidos,
correcciones, undo y finished.

Un feed finalizado rechaza secuencias posteriores y no puede alterar su snapshot
ni siquiera mediante un rebuild con igual secuencia. `watchFeed` continúa
disponible para lectores tardíos del resultado final, pero no admite nuevas
publicaciones.

## Datasource, repository y Riverpod

El datasource almacena por matchId, devuelve copias profundas y mantiene orden.
`watchFeed` registra el listener de broadcast antes de emitir el snapshot
inicial, evitando pérdida de actualizaciones inmediatas y limpiando la
suscripción al cancelarse el consumidor.

El repository expone solo snapshot, eventos posteriores, watch y rebuild.
Los IDs vacíos se rechazan. El controller serializa initialize y subscribe,
evita listeners acumulados, cancela en dispose y reacciona a la Mesa en modo
lectura. Se verificaron initialize/subscribe concurrentes, reconnect, gap,
recuperación y partido inexistente.

## Navegación, UX y accesibilidad

La ruta `/partidos/:matchId/en-vivo` resuelve dentro del shell. Una sesión
inexistente muestra error y no crea datos. La vista no contiene puntuación,
faltas, timeout, posesión editable, undo, finish ni reset.

Se verificaron 320 px, tablet y desktop sin overflow. Se reutilizan
`SbCard`, `SbStatusBadge`, feedback states, loading, section header y responsive
container. Los estados tienen texto además de color; el marcador, reloj,
posesión y cards conservan etiquetas semánticas básicas.

## Hallazgos y correcciones

### Bloqueantes

Ninguno después de las correcciones.

### Importantes

1. `ready` se exponía como `live`; ahora se publica como `paused`.
2. Un ID fuente repetido con secuencia distinta podía omitirse silenciosamente;
   ahora produce excepción tipada.
3. Los payloads anidados conservaban aliasing; ahora se congelan profundamente.
4. `watchFeed` y el controller podían perder una emisión inmediata durante el
   alta del listener; ahora existe un handshake determinista.
5. Un rebuild podía alterar un snapshot finished manteniendo la misma secuencia;
   ahora devuelve la proyección final almacenada sin mutarla.

### Menores

1. Los accesos del repository no rechazaban IDs vacíos; ahora lo hacen.

### Observaciones

- `matchStarted` queda reservado: SB-018 no genera un evento interno equivalente.
- `clockReset` se expresa mediante snapshot y no mediante evento público.
- Los streams permanecen legibles después de finished para consumidores tardíos;
  el cierre es de escritura.

## Tests y validación

- Tests heredados: 96.
- Tests funcionales SB-019: 18.
- Tests nuevos de auditoría: 13.
- Total: 127/127 aprobados.
- Skipped: 0.
- Analyze: 0 errores, 0 warnings y 39 infos legacy.
- Formato y `git diff --check`: correctos.

## Builds

No existen directorios `web/` ni `android/`. No se crearon plataformas ni se
instalaron SDKs durante la auditoría.

## Deuda y riesgos para SB-020

- El datasource sigue siendo volátil y de proceso único.
- Falta contrato serializable/versionado y cursor persistente.
- Falta autorización, backpressure y resolución distribuida de concurrencia.
- La accesibilidad puede ampliarse con anuncios live-region cuando exista una
  política de frecuencia para no saturar lectores de pantalla.
