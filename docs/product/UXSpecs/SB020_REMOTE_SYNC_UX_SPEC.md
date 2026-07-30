# SB-020 — UX de Remote Sync

## Partido en vivo

Panel compacto con estado semántico, pendientes y último error seguro. Contempla
idle, connecting, syncing, synchronized, offline, retry scheduled, conflict,
error y finished.

## Diagnóstico interno

Ruta `/internal/remote-sync/:matchId`. Expone conexión, secuencia local/remota,
pendientes, reintentos, cursor, último ack y conflicto. Acciones: forzar sync,
reintentar, reconectar y reconciliar.

No expone secretos ni payloads sensibles y no incluye controles deportivos. Usa
componentes DS-001 y un contenedor responsive.

## Responsive

- Mobile: una columna y acciones apilables.
- Tablet: contenido limitado y grupos de estado legibles.
- Desktop: ancho máximo mediante contenedor responsive.
