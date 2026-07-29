# PRD SB-017 — Convocatorias

## Objetivo

Permitir que un operador prepare, confirme y bloquee la convocatoria de cada
equipo de un partido en menos de dos minutos.

## Alcance

- Una convocatoria por partido y roster/equipo.
- Elegibilidad basada exclusivamente en `RosterMembership` vigente.
- Selección masiva, búsqueda, capitán, revisión, confirmación y bloqueo.
- Estados `draft`, `confirmed` y `locked`.
- Acceso desde el detalle del partido.

## Reglas de éxito

- Un borrador es editable; una confirmada restringe cambios; una bloqueada es
  inmutable.
- El dorsal se captura desde la membresía como snapshot operativo.
- No se admiten partidos cancelados o completados, equipos ajenos al partido,
  membresías inactivas, duplicados ni capitanes no convocados.

## Fuera de alcance

Quinteto inicial, sustituciones, eventos, estadísticas, faltas, tiempos
muertos, reloj, mesa de control y streaming.
