# AI_MEMORY.md

## Memoria operativa de Stream Básquet

### Filosofía

- Product first.
- Architecture second.
- Code third.
- Configuration before programming.
- One source of truth.
- MVP before infrastructure definitiva.

### Decisiones consolidadas

- Flutter como cliente principal.
- Clean Architecture + Feature First.
- Riverpod para estado.
- GoRouter para navegación.
- `Person` como base reutilizable.
- `Player` compone a `Person`.
- `RosterMembership` reemplaza conceptualmente la relación permanente Player → Team.
- `Player.teamId` permanece temporalmente por compatibilidad.
- Las bajas de membresía son lógicas.
- Drift se posterga hasta estabilizar el dominio.

### Estado conocido

Completado:

- App Shell.
- Clubs CRUD.
- Categories CRUD.
- Teams CRUD.
- Person y Player.
- Players CRUD.
- Season.
- Roster.
- RosterMembership.
- Reglas críticas y tests (9 tests unitarios).
- SB-014 (Seasons & Rosters).
- SB-015 (Hardening: deprecated fixes, dead code removal, governance pack).

Estado de verificación al cierre de SB-015:

- `flutter analyze`: 0 errors, 0 warnings, 34 infos.
- `flutter test`: 9/9 passed.
- Ramas: `feature/sb-006-seasons-rosters`. Sin merge a `main`.

Fuente de verdad de pertenencia:

- `RosterMembership` es la fuente de verdad para jugador ↔ equipo ↔ temporada.
- `Player.teamId` permanece como campo legacy por compatibilidad transitoria. No se usa en consultas nuevas de planteles.

Pendiente para MVP:

- Match (próximo sprint funcional: SB-016).
- Convocation.
- Control Table.
- GameEvent.
- Scoreboard.
- Estadísticas mínimas.

### Fuera del MVP inicial

- backend definitivo;
- auth completa (SB-008, pendiente);
- permisos completos;
- Drift (SB-007, fuera de alcance);
- sincronización multi-dispositivo;
- elegibilidad avanzada;
- streaming profesional;
- estadísticas avanzadas.

### Estado de la documentación

- `docs/ROADMAP.md`: actualizado con SB-014 real y Beta re-numerado.
- `docs/DECISION_LOG.md`: 39 ADRs registrados.
- `docs/DOMAIN_MODEL.md`: Season ✅ implementado.
- `docs/MVP_SUCCESS_CRITERIA.md`: 5/17 + 1 parcial.
- `CURRENT_PROJECT_STATE.md`: v2.0 actualizado.
- Gobernanza IA: 12 archivos en raíz + índices en `docs/`.

### Reglas para futuros agentes

- No reabrir decisiones consolidadas sin evidencia.
- No eliminar legacy sin migración.
- No implementar infraestructura antes del flujo principal.
- No confundir documentación futura con funcionalidad ya implementada.
