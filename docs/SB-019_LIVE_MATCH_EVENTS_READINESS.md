# SB-019 — Live Match Events Readiness

## Disponible

SB-018 deja una sesión única por partido, snapshots locked, reloj determinista
y un log secuencial auditable. `MatchEvent` conserva período, tiempo de juego,
timestamp real, equipo, valor y metadata.

## Condiciones para SB-019

- Definir contrato de publicación y consumidores de eventos.
- Definir persistencia/offline y reconciliación de secuencias.
- Separar evento operativo interno de evento público.
- Diseñar sustituciones, quinteto y estadísticas sin alterar snapshots SB-018.
- Mantener `finished` inmutable y las correcciones como nuevos eventos.

No se debe reconstruir la alineación desde RosterMembership vivo.
