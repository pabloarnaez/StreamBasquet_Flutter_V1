# SB-017 — Criterios de Aceptación

- [x] Existe como máximo una convocatoria por partido y roster.
- [x] El equipo convocante pertenece al partido.
- [x] Los elegibles provienen de membresías activas del roster.
- [x] No se usa `Player.teamId`.
- [x] No hay jugadores ni capitanes duplicados.
- [x] El capitán forma parte de la convocatoria.
- [x] El dorsal se preserva desde `RosterMembership`.
- [x] Draft es editable, confirmed restringe edición y locked es inmutable.
- [x] Partidos cancelados o completados no admiten nuevas convocatorias.
- [x] La UI permite búsqueda, selección total, limpieza, resumen y transiciones.
- [x] MatchDetailPage ofrece acceso sin incorporar el editor completo.
- [x] Hay rutas anidadas coherentes bajo `/partidos/:matchId/convocatorias`.
- [x] La suite cubre entidad/JSON, reglas y repository.
