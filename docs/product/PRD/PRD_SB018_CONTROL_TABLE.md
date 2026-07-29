# PRD SB-018 — Mesa de Control

## Objetivo

Operar un partido desde dos convocatorias bloqueadas, con marcador, reloj,
períodos, faltas, tiempos muertos, posesión y auditoría.

## Fuente de verdad

La sesión copia los snapshots `locked` de Convocation. No consulta
RosterMembership ni `Player.teamId` para reconstruir participantes.

## Reglas

- Una sesión por partido y reutilización idempotente.
- Dos convocatorias locked de equipos distintos.
- Reloj determinista mediante `ClockSource`.
- Todo cambio relevante genera un evento secuencial.
- Undo solo del último evento reversible no deshecho.
- Una sesión finished es inmutable.

## Fuera de alcance

Quintetos, sustituciones, estadísticas avanzadas, sincronización remota,
streaming y eventos públicos en vivo se difieren.
