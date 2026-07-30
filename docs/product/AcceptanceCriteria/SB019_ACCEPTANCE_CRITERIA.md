# SB-019 Acceptance Criteria

- [x] `MatchEvent` es la única fuente operativa.
- [x] Snapshot público preserva nombres y dorsales capturados.
- [x] Eventos técnicos se omiten y la secuencia pública permanece compacta.
- [x] Corrección y undo son eventos públicos auditables.
- [x] Deduplicación por ID y secuencia fuente.
- [x] `getEventsAfter` y `rebuildFeed` idempotente.
- [x] Gap de secuencia produce error tipado.
- [x] Finished cierra nuevas publicaciones.
- [x] Ruta pública válida e inválida cubiertas.
- [x] Vista de solo lectura responsive a 320 px.
- [x] Sin dependencias nuevas, skips ni esperas reales.
