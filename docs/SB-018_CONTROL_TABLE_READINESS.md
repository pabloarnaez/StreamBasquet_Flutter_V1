# SB-018 — Mesa de Control Readiness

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
