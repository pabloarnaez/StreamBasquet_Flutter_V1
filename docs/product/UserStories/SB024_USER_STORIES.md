# SB-024 — Historias de Usuario

## HU-01 — Ver partidos de hoy

Como usuario de una organización, quiero ver los partidos del día con hora local
del tenant, equipos, sede, estado, convocatoria y Mesa, para operar el día.

## HU-02 — Ver próximos partidos

Como usuario, quiero ver los próximos partidos a 7 días (máximo 10) ordenados
cronológicamente, para planificar.

## HU-03 — Ver convocatorias pendientes

Como coach/competitionAdmin, quiero ver los partidos con convocatorias incompletas
(faltante, draft, confirmed sin locked, roster faltante).

## HU-04 — Ver estado de Mesa de Control

Como tableOfficial/organizationAdmin, quiero conocer si la Mesa está sin sesión,
ready, running, paused o finished.

## HU-05 — Ver estado live/sync

Como operador, quiero conocer live, offline, reconnecting, pending, conflict y
sequence gap para actuar sobre sincronización.

## HU-06 — Ver alertas derivadas

Como usuario, quiero alertas de convocatoria faltante, Mesa no preparada, sync
pendiente, conflicto y datos incompletos, priorizadas por severidad.

## HU-07 — Ver métricas básicas

Como usuario, quiero métricas de hoy, próximos, convocatorias pendientes,
finalizados 7 días, sync pendiente, equipos activos y jugadores activos.

## HU-08 — Ver actividad reciente

Como usuario con permiso de auditoría, quiero ver los últimos 10 eventos de
auditoría del tenant.

## HU-09 — Usar accesos rápidos

Como usuario, quiero atajos a partidos, equipos, jugadores, temporadas, live y
administración filtrados por permiso, módulo y rol.

## HU-10 — Personalización por rol

Como usuario, quiero ver solo lo que mi rol autoriza (ver matriz en PRD §4).

## HU-11 — Aislamiento por organización

Como usuario de la org A, quiero que los datos de la org B nunca aparezcan.

## HU-12 — Cambio de tenant y logout

Como usuario multi-tenant, al cambiar de organización o cerrar sesión quiero que
toda la información previa se descarte.