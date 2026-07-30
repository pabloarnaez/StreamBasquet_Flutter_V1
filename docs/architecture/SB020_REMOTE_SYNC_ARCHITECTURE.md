# SB-020 — Arquitectura de Remote Sync

## Límite

`remote_sync` depende de la interfaz pública de `live_match_events`. Control
Table y roster no son dependencias. El remoto es un destino derivado.

## Flujo

`LiveMatchRepository → canonical serializers → envelope factory → outbox →
reconciliation → remote datasource → acknowledgement/cursor`

## Determinismo

Los mapas se ordenan recursivamente antes de codificarse. El envelope deriva su
identidad de partido, tipo, secuencia y versión. El checksum interno estable
simula integridad sin agregar dependencias; producción deberá reemplazarlo por
SHA-256 conservando la interfaz.

## Consistencia

- Un worker por partido evita doble ejecución.
- Outbox deduplica y entrega copias defensivas.
- La misma key y checksum devuelve ack duplicado seguro.
- La misma key con payload distinto crea conflicto.
- El cursor solo avanza por secuencia aceptada.
- Reconciliación nunca escribe en el feed local.

## Reintentos

`RetryPolicy` calcula backoff con reloj inyectado, sin waits reales. Fallos
transitorios se reprograman y permanentes quedan failed. Offline se decide antes
del transporte, pero después de preservar la proyección en outbox.

## Sustitución futura

Datasource remoto, outbox, conectividad y reloj son puertos. SB-021 puede usar
HTTP/WebSocket y persistencia local sin cambiar dominio ni UI.

