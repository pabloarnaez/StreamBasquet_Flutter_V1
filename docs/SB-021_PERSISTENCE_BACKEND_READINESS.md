# SB-021 — Persistence & Backend Readiness

## Puertos listos

- `RemoteLiveMatchDataSource`: transporte real con contrato de ack.
- `SyncOutboxRepository`: persistencia de envelopes, intentos y próximo retry.
- `SyncConflictRepository`: persistencia de conflictos auditables.
- `ConnectivityService`: estado real de red.
- `SyncClock`: conservar inyección para pruebas.

## Requisitos

1. Mantener schema `v1`, JSON canónico e idempotency key.
2. Usar SHA-256 en producción y versionar cambios de algoritmo.
3. Constraints únicos para operation ID e idempotency key.
4. Transacción atómica de ack, cursor y outbox.
5. Paginación por cursor sin saltos.
6. Orden deportivo por `sourceSequence`.
7. No importar Control Table desde infraestructura remota.
8. Probar reinicio, red intermitente y aceptación sin respuesta.

## Deuda deliberada

Las implementaciones actuales viven en memoria, no sobreviven al reinicio y no
incluyen seguridad, auth ni observabilidad externa.

