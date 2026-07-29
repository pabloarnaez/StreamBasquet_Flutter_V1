# Stream Básquet — Sprint SB-014: Temporadas, Planteles y Membresías

**Versión:** 1.0
**Fecha:** 2026-07-28
**Estado:** ✅ Completado

---

## 1. Resumen Ejecutivo

Implementación completa de las entidades Season, Roster y RosterMembership con CRUD, navegación, UI y reglas de negocio. Se introduce la fuente de verdad para pertenencia de jugadores a equipos por temporada, manteniendo `Player.teamId` como campo transicional.

## 2. Entidades Creadas

| Entidad | Propósito |
|---------|-----------|
| **Season** | Temporada con fechas de inicio/fin, estado (draft, active, completed, archived) |
| **Roster** | Plantel de un equipo para una temporada específica |
| **RosterMembership** | Membresía de un jugador en un plantel con dorsal, rol, joinedAt/leftAt |

## 3. Reglas de Negocio Implementadas

- **Season**: validación de rango de fechas (inicio anterior a fin), `acceptsNewMemberships` false en estado completed/archived
- **Roster**: `isLocked` true en estado closed/archived, máximo un activo por equipo+temporada
- **RosterMembership**: validación de jugador duplicado, dorsal duplicado, baja lógica (soft delete via `release()`), coherencia joinedAt/leftAt

## 4. Arquitectura

### Capa Domain (Dart puro, sin Flutter)
- `entities/` — Season, Roster, RosterMembership con Equatable, fromJson/toJson, copyWith
- `enums/` — SeasonStatus, RosterStatus, RosterMembershipStatus, RosterRole
- `repositories/` — SeasonRepository, RosterRepository, RosterMembershipRepository (abstractos)
- `services/` — RosterRules con validaciones estáticas centralizadas

### Capa Data
- `datasources/` — SeasonMemoryDataSource, RosterMemoryDataSource, RosterMembershipMemoryDataSource
- `mock/` — mock_seasons (2), mock_rosters (5), mock_roster_memberships (9), coherentes con clubs/teams/players existentes
- `repositories/` — SeasonRepositoryImpl, RosterRepositoryImpl, RosterMembershipRepositoryImpl

### Capa Presentation
- `providers/` — tournament_providers.dart con seasonListProvider, rosterListProvider, rosterMembershipListProvider + derivados (rostersByTeam, rostersBySeason, membershipsByRoster, playersInRoster)
- `widgets/` — SeasonForm, RosterForm, RosterMemberForm (con validaciones y dropdowns)
- `pages/` — SeasonListPage, SeasonFormPage, SeasonDetailPage, RosterFormPage (desde TeamDetailPage), RosterDetailPage (con CRUD de miembros)

## 5. Navegación

### Nuevas rutas
| Ruta | Página |
|------|--------|
| `/temporadas` | SeasonListPage (branch en AppShell) |
| `/temporadas/nueva` | SeasonFormPage (crear) |
| `/temporadas/:seasonId` | SeasonDetailPage |
| `/temporadas/:seasonId/editar` | SeasonFormPage (editar) |
| `/clubes/:clubId/.../equipos/:teamId/planteles/nuevo` | RosterFormPage (crear) |
| `/clubes/:clubId/.../equipos/:teamId/planteles/:rosterId` | RosterDetailPage |
| `/clubes/:clubId/.../equipos/:teamId/planteles/:rosterId/editar` | RosterFormPage (editar) |

### StatefulShellRoute actualizado
- 9 branches en AppRouter (vs 6 anteriores)
- Branch "Temporadas" agregado al AppShell (índice 5)
- Sub-rutas anidadas bajo Club→Categoría→Equipo→Plantel

## 6. Archivos Creados (28)

| Categoría | Archivos |
|-----------|----------|
| Enums (4) | `season_status.dart`, `roster_status.dart`, `roster_membership_status.dart`, `roster_role.dart` |
| Entidades (3) | `season.dart`, `roster.dart`, `roster_membership.dart` |
| Repos abstractos (3) | `season_repository.dart`, `roster_repository.dart`, `roster_membership_repository.dart` |
| Datasources (3) | `season_memory_data_source.dart`, `roster_memory_data_source.dart`, `roster_membership_memory_data_source.dart` |
| Mocks (3) | `mock_seasons.dart`, `mock_rosters.dart`, `mock_roster_memberships.dart` |
| Repo impls (3) | `season_repository_impl.dart`, `roster_repository_impl.dart`, `roster_membership_repository_impl.dart` |
| Providers (1) | `tournament_providers.dart` |
| Service (1) | `roster_rules.dart` |
| Form widgets (3) | `season_form.dart`, `roster_form.dart`, `roster_member_form.dart` |
| Pages (5) | `season_list_page.dart`, `season_form_page.dart`, `season_detail_page.dart`, `roster_detail_page.dart`, `roster_form_page.dart` |

## 7. Archivos Modificados (5)

| Archivo | Cambio |
|---------|--------|
| `lib/core/router/app_routes.dart` | Definiciones de rutas /temporadas, /planteles |
| `lib/core/router/app_router.dart` | StatefulShellBranch para Temporadas, rutas anidadas de planteles |
| `lib/shared/widgets/navigation/app_shell.dart` | Item "Temporadas" en NavigationBar |
| `lib/features/clubs/presentation/pages/team_detail_page.dart` | Sección Planteles con lista, botón Crear, navegación a detalle |
| `lib/features/players/domain/entities/player.dart` | `teamId` documentado como TRANSITIONAL |

## 8. Datos Mock

### Mock RosterMemberships (9 registros)
| ID | Roster | Player | Dorsal | Rol | Estado |
|----|--------|--------|--------|-----|--------|
| rm-1 | roster-1 (SBC Primera 2026) | 1 (Juan Pérez) | 7 | Player | Activo |
| rm-2 | roster-1 | 2 (María García) | 10 | Player | Activo |
| rm-3 | roster-1 | 3 (Carlos López) | 5 | Player | Activo |
| rm-4 | roster-1 | 4 (Ana Martínez) | 14 | Player | Activo |
| rm-5 | roster-1 | 5 (Pedro Rodríguez) | 12 | Player | Activo |
| rm-6 | roster-3 (SBC Reserva 2025) | 1 (Juan Pérez) | 7 | Player | Baja histórica (2025) |
| rm-7 | roster-4 (CABA Primera 2026) | 6 (Lucía Fernández) | 8 | Player | Activo |
| rm-8 | roster-4 | 7 (Diego Silva) | 22 | Player | Activo |
| rm-9 | roster-5 (ADC Primera 2026) | 8 (Sofía Torres) | 3 | Player | Activo |

## 9. Resultados de Calidad

| Métrica | Resultado |
|---------|-----------|
| `flutter analyze` | **0 errors, 0 warnings** (45 infos pre-existentes) |
| `flutter test` | **9/9 tests passed** |
| Tests incluidos | `test/features/tournaments/domain/roster_rules_test.dart` |

### Detalle de tests (9)
1. Season: rechaza fecha inicio >= fecha fin
2. RosterMembership: rechaza jugador duplicado en mismo plantel
3. RosterMembership: rechaza dorsal duplicado en mismo plantel
4. RosterMembership: baja lógica conserva registro y completa historial
5. RosterMembership: rechaza baja anterior a la fecha de alta
6. RosterMembership: rechaza altas en temporada completada
7. Roster: bloquea modificaciones cuando plantel está cerrado
8. Roster: selecciona el roster activo del equipo y temporada
9. Roster: rechaza más de un roster activo para equipo y temporada

## 10. Decisiones de Diseño

1. **teamId transicional**: No se elimina `Player.teamId` ni se migran datos existentes para evitar romper funcionalidad. Se eliminará en sprint futuro cuando toda la UI consuma RosterMembership.

2. **Soft delete nativo**: `RosterMembershipMemoryDataSource.delete()` no borra el registro, llama a `release()` que completa `leftAt`, cambia status a `released` y `isActive = false`. El historial se conserva.

3. **RosterRules como service**: Las reglas de negocio están centralizadas en `RosterRules` (domain/services/) en lugar de dispersas en datasources. Cada validación es un método estático que puede ser testeado sin instanciar datasources.

4. **Mock data coherence**: Los mocks de rosters y memberships usan IDs reales de clubs, categorías, equipos y jugadores existentes. Ej: roster-1 pertenece al team-1 (SBC Primera), rm-1 apunta a player '1' (Juan Pérez).

5. **SBFormSection con `child`**: Se corrigió el uso de `SBFormSection` que espera `child` (no `children`). Los forms envuelven sus campos en `Column(children: [...])` y lo pasan como `child`.

## 11. Problemas Corregidos Durante el Sprint

| # | Problema | Archivo | Solución |
|---|----------|---------|----------|
| 1 | Import path incorrecto `input/` → `inputs/` | 3 form widgets | Corregido |
| 2 | `SBFormSection` recibía `children` en vez de `child` | 3 form widgets | Envuelto en Column como `child` |
| 3 | `inputFormatters` no existe en `SBInput` | `season_form.dart` | Eliminado, se usa solo `keyboardType` |
| 4 | `)]` faltante en `.map()` de rosters | `season_detail_page.dart` | Agregado `)` para cerrar `.map()` |
| 5 | Unused imports | `roster_form_page.dart`, `season_form_page.dart` | Eliminados |
| 6 | Test fallaba por dorsal duplicado con mock | `roster_rules_test.dart` | Cambiado shirtNumber a 99 |
| 7 | `Season` tiene `archiveSeason()` referenciado en `season_detail_page.dart` | Provider | Método existe en `SeasonListNotifier` |

## 12. Riesgos y Deuda Técnica

| # | Item | Tipo | Mitigación |
|---|------|------|-----------|
| 1 | Datasources en memoria | Deuda | Migrar a Drift en SB-007 |
| 2 | `Player.teamId` puede confundir | Riesgo | Documentado como TRANSITIONAL |
| 3 | Sin restricciones federativas | Scope | Fuera de alcance de SB-014 |
| 4 | Sin elegibilidad (edad/género) | Scope | Fuera de alcance de SB-014 |
| 5 | Sin Convocatorias (MatchCall) | Scope | Sprint futuro SB-013 |
| 6 | `withOpacity` deprecated en season_list/detail | Info | Usar `.withValues()` (deuda estética) |
| 7 | 45 infos de estilo pre-existentes | Info | Sin impacto funcional |

## 13. Estado del Workspace

```
git status:      ~33 archivos modificados/sin commit
flutter analyze: 0 errors, 0 warnings
flutter test:    9/9 All tests passed!
CURRENT_PROJECT_STATE.md: v1.2 (actualizado)
```

## 14. Instrucciones para Continuar

### Pre-commit
```bash
git diff --stat                   # revisar alcance
git add -A
git commit -m "SB-014: Seasons, Rosters, RosterMembership"
```

### Próximo sprint (elegir uno)
| Sprint | Descripción | Dependencias | Esfuerzo |
|--------|------------|-------------|----------|
| **SB-007** | Migrar datasources a Drift (SQLite local) | Domain entities estables | 2 sprints |
| **SB-013** | Matches CRUD completo + alineaciones con RosterMembership | RosterMembership (listo) | 2 sprints |
| **SB-008** | Auth real con login, guards de ruta, token persistente | Ninguna | 2 sprints |

### Archivos clave
- `lib/features/tournaments/domain/entities/` — Season, Roster, RosterMembership (entities estables)
- `lib/features/tournaments/domain/services/roster_rules.dart` — reglas de negocio centralizadas
- `lib/features/tournaments/data/datasources/` — datasources memory (a migrar a Drift)
- `lib/features/tournaments/presentation/providers/tournament_providers.dart` — providers Riverpod
- `CURRENT_PROJECT_STATE.md` — snapshot actual del proyecto
- `docs/SB-014_REPORT.md` — este archivo
