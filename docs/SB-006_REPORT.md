# Stream Básquet — Sprint SB-006: Temporadas, Planteles y Membresías

**Versión:** 1.0
**Fecha:** 2026-07-28
**Estado:** ✅ Completado

---

## Resumen Ejecutivo

Implementación completa de las entidades Season, Roster y RosterMembership con CRUD, navegación, UI y reglas de negocio. Se introduce la fuente de verdad para pertenencia de jugadores a equipos por temporada, manteniendo `Player.teamId` como campo transicional.

## Entidades Creadas

| Entidad | Propósito |
|---------|-----------|
| **Season** | Temporada con fechas de inicio/fin, estado (draft, active, completed, archived) |
| **Roster** | Plantel de un equipo para una temporada específica |
| **RosterMembership** | Membresía de un jugador en un plantel con dorsal, rol, joinedAt/leftAt |

## Reglas de Negocio Implementadas

- Season: validación de rango de fechas (inicio anterior a fin), bloqueo de altas en temporada completada/archivada
- Roster: bloqueo de modificaciones en plantel cerrado/archivado, un único activo por equipo+temporada
- RosterMembership: validación de jugador duplicado, dorsal duplicado, baja lógica (soft delete), coherencia joinedAt/leftAt

## Archivos Creados (28)

**Enums:** `season_status.dart`, `roster_status.dart`, `roster_membership_status.dart`, `roster_role.dart`
**Entidades:** `season.dart`, `roster.dart`, `roster_membership.dart`
**Repositorios abstractos:** `season_repository.dart`, `roster_repository.dart`, `roster_membership_repository.dart`
**Datasources:** `season_memory_data_source.dart`, `roster_memory_data_source.dart`, `roster_membership_memory_data_source.dart`
**Mocks:** `mock_seasons.dart`, `mock_rosters.dart`, `mock_roster_memberships.dart` (2 seasons, 5 rosters, 9 memberships)
**Repository implementations:** `season_repository_impl.dart`, `roster_repository_impl.dart`, `roster_membership_repository_impl.dart`
**Providers:** `tournament_providers.dart` (seasonListProvider, rosterListProvider, rosterMembershipListProvider + derivados)
**Service:** `roster_rules.dart` (RosterRules)
**Form widgets:** `season_form.dart`, `roster_form.dart`, `roster_member_form.dart`
**Pages:** `season_list_page.dart`, `season_form_page.dart`, `season_detail_page.dart`, `roster_detail_page.dart`, `roster_form_page.dart`

## Archivos Modificados (5)

- `lib/core/router/app_routes.dart` — rutas /temporadas, /clubes/:clubId/.../planteles/...
- `lib/core/router/app_router.dart` — 9 StatefulShellBranch items, rutas anidadas
- `lib/shared/widgets/navigation/app_shell.dart` — ítem "Temporadas" en NavigationBar
- `lib/features/clubs/presentation/pages/team_detail_page.dart` — sección Planteles con CRUD
- `lib/features/players/domain/entities/player.dart` — `teamId` marcado como TRANSITIONAL

## Resultados de Calidad

| Métrica | Resultado |
|---------|-----------|
| `flutter analyze` | 0 errors, 0 warnings (45 infos pre-existentes) |
| `flutter test` | 9/9 tests passed |

**Detalle de infos** (todas pre-existentes, ninguna introducida por SB-006):
- `dangling_library_doc_comments` — barrel files sin directiva `library`
- `prefer_const_constructors` — widgets sin `const` en constructores
- `curly_braces_in_flow_control_structures` — if sin llaves
- `deprecated_member_use` — `withOpacity` y `value` en DropdownButtonFormField
- `prefer_single_quotes`, `use_super_parameters`, `unnecessary_underscores`, `use_build_context_synchronously`

## Decisiones de Diseño

1. **teamId transicional**: No se elimina `Player.teamId` ni se migran datos existentes para evitar romper funcionalidad. Se eliminará en sprint futuro.
2. **Memory datasource**: Soft delete en `RosterMembershipMemoryDataSource.delete()` — llama a `release()` que completa el historial en lugar de borrar el registro.
3. **RosterRules como service**: Las reglas de negocio están centralizadas en `RosterRules` para facilitar testing y eventual migración a backend.
4. **Mock data coherence**: Los mocks de rosters/memberships usan IDs existentes de clubs, categories, teams y players mock.

## Riesgos y Deuda Técnica

- Ninguna interfaz de Season, Roster, RosterMembership se conecta a Drift aún — backlog
- `Player.teamId` puede confundir hasta su eliminación — mitigado con doc comment
- No se implementaron restricciones federativas complejas (edad, género, licencias) — fuera de alcance

## Para Continuar Trabajando

### Estado actual del workspace
- `git status` — hay cambios sin commit en ~33 archivos
- `flutter analyze` — 0 errors, 0 warnings (ok para commit)
- `flutter test` — 9/9 pasando
- `CURRENT_PROJECT_STATE.md` actualizado a v1.2

### Checklist pre-commit sugerido
- [ ] Revisar `git diff --stat` para confirmar alcance
- [ ] Verificar que no haya `print()` o `debugPrint()` residuales
- [ ] Verificar que `Player.teamId` esté correctamente documentado como TRANSITIONAL
- [ ] Confirmar que mock data sea coherente (IDs referenciados existen)
- [ ] Hacer `git add -A && git commit -m "SB-006: Seasons, Rosters, RosterMembership"`

### Próximos sprints (elegir uno)
| Sprint | Descripción | Dependencias | Esfuerzo |
|--------|------------|-------------|----------|
| **SB-007** | Migrar datasources a Drift (SQLite local) | Domain entities estables | 2 sprints |
| **SB-013** | Matches CRUD completo + alineaciones con RosterMembership | RosterMembership (listo en SB-006) | 2 sprints |
| **SB-008** | Auth real con login, guards de ruta, token persistente | Ninguna (independiente) | 2 sprints |

### Archivos clave para el próximo sprint
- `lib/features/tournaments/domain/entities/` — Season, Roster, RosterMembership (entities estables)
- `lib/features/tournaments/domain/services/roster_rules.dart` — reglas de negocio centralizadas
- `lib/features/tournaments/data/datasources/` — datasources memory (a migrar a Drift en SB-007)
- `lib/features/tournaments/presentation/providers/tournament_providers.dart` — providers Riverpod
- `CURRENT_PROJECT_STATE.md` — snapshot actual del proyecto
