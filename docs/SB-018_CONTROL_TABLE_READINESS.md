# SB-018 — Mesa de Control Readiness

> INT-001 integrado localmente: Mesa de Control debe consumir exclusivamente
> convocatorias `locked`, preservando roster, equipo, dorsal y capitán del
> snapshot. No debe recalcular pertenencia mediante `Player.teamId`.

## Dependencias disponibles

- Match con estados tipados.
- Convocation confirmada o bloqueada por plantel.
- Dorsal y pertenencia derivados de RosterMembership.

## Condición de entrada

La Mesa de Control debe aceptar únicamente convocatorias bloqueadas y conservar
la lista recibida como snapshot del partido. No debe editar planteles ni
convocatorias.

## Próximo alcance sugerido

- preparación de partido;
- validación de dos convocatorias;
- inicio controlado;
- reloj y períodos;
- registro de eventos como trabajo posterior.

Eventos, estadísticas, sustituciones y quinteto quedan fuera hasta contar con
una especificación funcional aprobada.
