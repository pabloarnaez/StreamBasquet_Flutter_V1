# SB-020 — Criterios de aceptación

- [x] Serializadores `v1` y JSON canónico.
- [x] Identificador, idempotency key y checksum deterministas.
- [x] Outbox deduplicada con estados tipados.
- [x] Orden por `sourceSequence`; evento precede snapshot a igual secuencia.
- [x] Cursor y reconciliación detectan gap, divergencia y remoto cerrado.
- [x] Ack perdido después de aceptación no duplica datos.
- [x] Offline conserva pendientes y online recupera con un worker por partido.
- [x] Finished drena pendientes, publica final y cierra remoto.
- [x] Riverpod no dispara sincronización desde `build`.
- [x] Ruta interna y panel integrado al partido en vivo.
- [x] Diagnóstico no muta Mesa de Control.
- [x] Tests usan reloj falso y no realizan esperas reales.
