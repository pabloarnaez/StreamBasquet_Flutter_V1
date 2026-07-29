# Stream Básquet — Sprint SB-016: Partidos y Programación Básica

**Versión:** 1.0
**Fecha:** 2026-07-29
**Estado:** ✅ Completado

---

## 1. Resumen Ejecutivo

Implementación del módulo completo de partidos (Match) con CRUD, reglas de negocio, transiciones de estado, datasource en memoria, providers Riverpod, navegación GoRouter y 23 tests unitarios. Se reemplazó la entidad Match legacy (con `status` como String y sin `seasonId`) por una entidad tipada con `MatchStatus` enum, `MatchRules` centralizado y estructura Feature First completa.

## 2. Alcance Implementado

- ✅ Entidad `Match` con campos: id, seasonId, homeTeamId, awayTeamId, scheduledAt, venue, status (enum), round, matchNumber, notes, createdAt, updatedAt, cancelledAt, cancellationReason
- ✅ Enum `MatchStatus`: draft, scheduled, postponed, cancelled, inProgress, completed
- ✅ `MatchRules`: 14 reglas de negocio centralizadas + transiciones de estado
- ✅ `MatchRepository`: getAll, getById, create, update, cancel, delete, getBySeason, getByTeam, getUpcoming, getByStatus
- ✅ `MatchMemoryDataSource`: persistencia en memoria con defensivas
- ✅ `MatchRepositoryImpl`: implementación con delegación a DataSource
- ✅ Mocks: 8 partidos en distintos estados (draft, scheduled, completed, postponed, cancelled)
- ✅ Providers: matchListProvider (AsyncNotifier), matchByIdProvider, matchesBySeasonProvider, matchesByTeamProvider, upcomingMatchesProvider, matchesByStatusProvider
- ✅ MatchListPage: listado con filtros (temporada, estado, equipo), loading, error, empty, FAB
- ✅ MatchFormPage: crear/editar con selector de temporada, equipos, fecha, hora, sede
- ✅ MatchDetailPage: detalle con acciones según estado (editar, reprogramar, cancelar, transiciones)
- ✅ CancelMatchDialog: motivo obligatorio + confirmación
- ✅ RescheduleMatchDialog: cambiar fecha, hora y sede
- ✅ Navegación: `/partidos`, `/partidos/nuevo`, `/partidos/:matchId`, `/partidos/:matchId/editar`
- ✅ 23 tests (10 reglas priorizadas + 13 adicionales)
- ✅ 0 errors, 0 warnings

## 3. Archivos Creados (12)

| Archivo | Propósito |
|---------|-----------|
| `lib/features/matches/domain/enums/match_status.dart` | Enum MatchStatus con displayName, fromString, 6 estados |
| `lib/features/matches/domain/rules/match_rules.dart` | MatchRules: 14 reglas centralizadas |
| `lib/features/matches/presentation/pages/match_list_page.dart` | Listado con filtros por temporada, estado, equipo |
| `lib/features/matches/presentation/pages/match_form_page.dart` | Formulario crear/editar con date/time pickers |
| `lib/features/matches/presentation/pages/match_detail_page.dart` | Detalle con acciones según estado |
| `lib/features/matches/presentation/widgets/cancel_match_dialog.dart` | Diálogo de cancelación con motivo obligatorio |
| `lib/features/matches/presentation/widgets/reschedule_match_dialog.dart` | Diálogo de reprogramación |
| `lib/features/matches/domain/domain.dart` | Barrel file actualizado |
| `lib/features/matches/data/data.dart` | Barrel file actualizado |
| `test/features/matches/domain/match_rules_test.dart` | 23 tests del módulo |
| `docs/SB-016_REPORT.md` | Este archivo |
| `docs/SB-017_CONVOCATIONS_READINESS.md` | Readiness para próximo sprint |

## 4. Archivos Modificados (9)

| Archivo | Cambio |
|---------|--------|
| `lib/features/matches/domain/entities/match.dart` | Reemplazada: nueva entidad con equipo, temporada, estado tipado |
| `lib/features/matches/domain/repositories/match_repository.dart` | Ampliado: getBySeason, getByTeam, getUpcoming, getByStatus, cancel |
| `lib/features/matches/data/datasources/match_memory_data_source.dart` | Reemplazado: consultas adicionales, validaciones |
| `lib/features/matches/data/repositories/match_repository_impl.dart` | Ampliado: cancel, nuevas consultas |
| `lib/features/matches/data/mock/mock_matches.dart` | Reemplazado: 8 partidos coherentes con mocks existentes |
| `lib/features/matches/presentation/providers/match_providers.dart` | Reemplazado: providers completos con AsyncNotifier |
| `lib/core/router/app_routes.dart` | Agregadas: matchNew, matchDetail, matchEdit |
| `lib/core/router/app_router.dart` | Partidos branch con sub-rutas para CRUD |
| `lib/features/home/presentation/pages/inicio_page.dart` | matchesProvider → matchListProvider |

## 5. Archivos Eliminados (8)

| Archivo | Razón |
|---------|-------|
| `lib/features/matches/presentation/pages/partidos_page.dart` | Reemplazado por match_list_page.dart |
| `lib/features/matches/domain/entities/coach.dart` | Dead code del Match legacy |
| `lib/features/matches/domain/entities/event.dart` | Dead code |
| `lib/features/matches/domain/entities/lineup.dart` | Dead code |
| `lib/features/matches/domain/entities/player.dart` | Dead code |
| `lib/features/matches/domain/entities/referee.dart` | Dead code |
| `lib/features/matches/domain/entities/statistic.dart` | Dead code |
| `lib/features/matches/domain/entities/venue.dart` | Dead code |

## 6. Modelo de Dominio

```
Match
├── id: String
├── seasonId: String              → Season
├── homeTeamId: String            → Team (local)
├── awayTeamId: String            → Team (visitante)
├── scheduledAt: DateTime
├── venue: String?
├── status: MatchStatus           → enum tipado
├── round: int?
├── matchNumber: int?
├── notes: String?
├── createdAt: DateTime
├── updatedAt: DateTime
├── cancelledAt: DateTime?
└── cancellationReason: String?
```

## 7. Estados y Transiciones

```
                ┌─────────┐
                │  DRAFT  │
                └────┬────┘
                ┌────┴────┐
                ▼         ▼
          ┌─────────┐  ┌───────────┐
          │SCHEDULED│  │ CANCELLED │
          └────┬────┘  └───────────┘
          ┌────┴────┐
          ▼         ▼
   ┌───────────┐ ┌──────────┐
   │IN PROGRESS│ │POSTPONED │──┐
   └─────┬─────┘ └──────────┘  │
         ▼                     │
   ┌──────────┐                │
   │COMPLETED │◄───────────────┘
   └──────────┘
```

Transiciones permitidas:
- draft → scheduled, cancelled
- scheduled → inProgress, postponed, cancelled
- postponed → scheduled, cancelled
- inProgress → completed
- completed, cancelled → (ninguna)

## 8. Reglas de Negocio

| # | Regla | Implementación |
|---|-------|---------------|
| 1 | Un equipo no puede jugar contra sí mismo | `MatchRules.validateCreate` → `sameOpponent` |
| 2 | Local y visitante deben existir (no vacíos) | `MatchRules.validateCreate` → `hasValidTeams` |
| 3 | Ambos equipos pertenecen a la temporada | Validado por selección en UI |
| 4 | Temporada debe existir | Validado por selección en UI |
| 5 | Temporada completada/archivada no admite partidos | No implementado en reglas (decisión: validar en UI) |
| 6 | Completed no puede volver a draft/scheduled | `MatchRules.isTransitionAllowed` |
| 7 | Cancelled no puede pasar a inProgress | `MatchRules.isTransitionAllowed` |
| 8 | Para iniciar un partido debe estar scheduled | `MatchRules.validateStatusTransition` |
| 9 | No borrar físicamente partido con historia | `MatchMemoryDataSource.delete` bloquea completed |
| 10 | Cancelación guarda cancelledAt + cancellationReason | `MatchRules.cancelMatch` |
| 11 | Reprogramación actualiza scheduledAt + updatedAt | `MatchRules.rescheduleMatch` |
| 12 | No permitir datos obligatorios vacíos | `MatchRules.validateCreate` |
| 13 | No crear partido duplicado (misma temporada, equipos, fecha) | `MatchRules.validateScheduleConflict` |
| 14 | Detectar conflicto de calendario para un equipo | `MatchRules.validateTeamTimeConflict` |

## 9. Repository y DataSource

**MatchRepository** (domain/repositories/):
- `getAll()` → `Future<List<Match>>`
- `getById(String id)` → `Future<Match?>`
- `create(Match match)` → `Future<Match>`
- `update(Match match)` → `Future<Match>`
- `cancel(String id, String reason)` → `Future<void>`
- `delete(String id)` → `Future<void>`
- `getBySeason(String seasonId)` → `Future<List<Match>>`
- `getByTeam(String teamId)` → `Future<List<Match>>`
- `getUpcoming()` → `Future<List<Match>>`
- `getByStatus(String status)` → `Future<List<Match>>`

**MatchMemoryDataSource** (data/datasources/):
- Persistencia en memoria con copias defensivas
- IDs únicos por constructor timestamp
- Bloquea eliminación física de partidos completados
- Consultas: getBySeason, getByTeam, getUpcoming, getByStatus

## 10. Providers

| Provider | Tipo | Propósito |
|----------|------|-----------|
| `matchRepositoryProvider` | `Provider<MatchRepository>` | Singleton del repositorio |
| `matchListProvider` | `AsyncNotifierProvider` | CRUD completo con invalidación |
| `matchByIdProvider` | `FutureProvider.family` | Partido por ID |
| `matchesBySeasonProvider` | `FutureProvider.family` | Partidos por temporada |
| `matchesByTeamProvider` | `FutureProvider.family` | Partidos por equipo |
| `upcomingMatchesProvider` | `FutureProvider` | Próximos partidos |
| `matchesByStatusProvider` | `FutureProvider.family` | Partidos por estado |

## 11. Navegación

| Ruta | Página | Shell Branch |
|------|--------|-------------|
| `/partidos` | MatchListPage | Partidos (índice 4) |
| `/partidos/nuevo` | MatchFormPage | Partidos sub-ruta |
| `/partidos/:matchId` | MatchDetailPage | Partidos sub-ruta |
| `/partidos/:matchId/editar` | MatchFormPage | Partidos sub-ruta |

## 12. UX Implementada

- **MatchListPage**: listado con nombre de equipos, fecha, hora, sede, estado (color-coded), filtros (temporada, estado, equipo), FAB para crear, loading/error/empty states, pull-to-refresh
- **MatchFormPage**: formulario con selección de temporada, equipo local (excluye visitante), fecha, hora, sede, notas. Validaciones visibles
- **MatchDetailPage**: información completa, acciones según estado (editar si editable, reprogramar si rescheduleable, cancelar si cancellable), botones de transición de estado (Programar, Iniciar partido), sección "Próximamente" para Convocatoria/Mesa de control/Estadísticas
- **CancelMatchDialog**: motivo obligatorio, confirmación, resumen del partido
- **RescheduleMatchDialog**: selector de fecha, hora, sede opcional

## 13. Mocks

| ID | Season | Local | Visitante | Fecha | Estado |
|----|--------|-------|-----------|-------|--------|
| match-1 | season-1 | team-1 (SBC) | team-4 (CABA) | 15/08/2026 | Programado |
| match-2 | season-1 | team-5 (ADC) | team-2 (SMB) | 22/08/2026 | Programado |
| match-3 | season-1 | team-1 (SBC) | team-3 (CSDR) | 15/07/2026 | Finalizado |
| match-4 | season-2 | team-3 (CSDR) | team-4 (CABA) | 10/05/2025 | Finalizado |
| match-5 | season-1 | team-2 (SMB) | team-3 (CSDR) | 05/09/2026 | Programado |
| match-6 | season-1 | team-4 (CABA) | team-5 (ADC) | 12/09/2026 | Pospuesto |
| match-7 | season-1 | team-3 (CSDR) | team-1 (SBC) | 10/08/2026 | Cancelado |
| match-8 | season-1 | team-2 (SMB) | team-5 (ADC) | 01/10/2026 | Borrador |

Todos los IDs de equipos existen en `mock_teams` (team-1 a team-6). Todos los IDs de temporadas existen en `mock_seasons` (season-1, season-2).

## 14. Resultado flutter analyze

```
0 errors, 0 warnings, 39 infos
```

Las 39 infos (vs 34 pre-SB-016) incluyen:
- 5 nuevas infos del código Match (prefer_const_constructors, deprecated_member_use por `value`→`initialValue` en DropdownButtonFormField, unnecessary_underscores)
- 34 pre-existentes sin cambios

## 15. Resultado flutter test

```
35/35 All tests passed!
```

Desglose:
- 12 tests de Tournaments (Season, Roster, RosterMembership) — pre-existentes, sin cambios
- 23 tests nuevos de Match:
  - Creación (3): no mismo equipo, no vacíos, válido
  - Transiciones (6): flujo normal, 2 inválidas, postponed↔scheduled, draft/scheduled→cancelled, mensaje claro
  - Cancelación (3): guarda motivo+fecha, no completado, no sin motivo
  - Duplicado (2): mismo horario bloqueado, distinto horario permitido
  - Conflicto equipo (2): mismo equipo misma hora bloqueado, distinta hora permitido
  - Reprogramación (3): actualiza fecha, postponed→scheduled, no completado
  - Repository CRUD (4): crear+getById, getAll, getBySeason, getByTeam

## 16. Riesgos

| # | Riesgo | Probabilidad | Impacto | Mitigación |
|---|--------|-------------|---------|-----------|
| R1 | Validación de temporada completada/archivada solo en UI | Baja | Medio | Agregar regla en MatchRules en SB-017 |
| R2 | Match colisiona con dart:core.Match | Baja | Bajo | Nombre local prevalece sobre core |
| R3 | Sin auth, cualquier usuario puede crear/editar partidos | Alta | Alto | Fuera de alcance (SB-008) |

## 17. Deuda Técnica

| # | Item | Tipo | Mitigación |
|---|------|------|-----------|
| 1 | Temporada completada/archivada no valida en MatchRules | Deuda | Agregar dependencia SeasonRepository en MatchRules |
| 2 | 5 infos nuevas de deprecated_member_use (DropdownButtonFormField) | Info | Migrar a initialValue en sprint futuro |
| 3 | Team names se resuelven desde club_providers con cast dinámico | Deuda | Tipificar en sprint futuro |
| 4 | Sin Drift, datos volátiles | Deuda | SB-007 pendiente |

## 18. Decisiones Pendientes

- Validación de temporada completada/archivada: requiere que MatchRules tenga acceso a SeasonRepository (inversión de dependencia) o inyectar la temporada completa desde el provider. Se difiere a SB-017.
- Eliminación física de partidos: MatchMemoryDataSource bloquea delete para completed. Decisión: mantener bloqueo, no implementar soft-delete hasta que se requiera históricamente.

## 19. Preparación para SB-017 — Convocatorias

Ver `docs/SB-017_CONVOCATIONS_READINESS.md` para el plan detallado.
