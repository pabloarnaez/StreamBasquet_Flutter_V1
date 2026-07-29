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
- Reglas críticas y tests.

Pendiente para MVP:

- Match.
- Convocation.
- Control Table.
- GameEvent.
- Scoreboard.
- Estadísticas mínimas.

### Fuera del MVP inicial

- backend definitivo;
- auth completa;
- permisos completos;
- Drift;
- sincronización multi-dispositivo;
- elegibilidad avanzada;
- streaming profesional;
- estadísticas avanzadas.

### Reglas para futuros agentes

- No reabrir decisiones consolidadas sin evidencia.
- No eliminar legacy sin migración.
- No implementar infraestructura antes del flujo principal.
- No confundir documentación futura con funcionalidad ya implementada.
