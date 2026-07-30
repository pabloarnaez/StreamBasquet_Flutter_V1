# PRD — SB-020 Remote Sync

## Objetivo

Publicar el feed público de SB-019 en una frontera remota simulada sin
modificar la Mesa de Control ni convertir el transporte en fuente de verdad.

## Alcance

- Esquema versionado `v1` para snapshot y eventos públicos.
- Outbox local idempotente, cursor remoto y reconciliación.
- Conectividad online, degradada y offline.
- Reintentos deterministas, conflictos explícitos y cierre de feeds finished.
- Estado operativo Riverpod, panel compacto y diagnóstico interno.

## Fuera de alcance

Backend real, autenticación, WebSocket/SSE, Drift, cifrado de secretos,
telemetría externa y edición de datos deportivos desde diagnóstico.

## Fuente de verdad

`LiveMatchRepository` es la única entrada deportiva. Remote Sync solo serializa
y transporta snapshots públicos ya construidos. Nunca consulta roster vivo ni
modifica Control Table.

## Métricas de aceptación

- Repetir una operación produce el mismo identificador, idempotency key y
  checksum.
- Reintentar una aceptación incierta no duplica eventos.
- Offline conserva outbox y la reconexión drena en orden.
- Un conflicto detiene el avance sin sobrescribir el origen local.
- Finished sincroniza pendientes, publica el snapshot final y cierra remoto.

