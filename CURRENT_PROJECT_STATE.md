# Stream Básquet — Estado Actual del Proyecto

> SB-018 agrega Mesa de Control sobre dos snapshots de convocatorias `locked`.
> La sesión es única por partido, posee reloj determinista, eventos auditables,
> undo limitado y estado `finished` inmutable.

**Fecha:** 2026-07-29  
**Versión del documento:** 3.0  
**Propósito:** Diagnóstico completo del proyecto. Actualizado durante SB-017 (Convocatorias).

---

## 1. Resumen Ejecutivo

Stream Básquet es una plataforma Flutter para gestión integral del básquet (clubes, equipos, jugadores, partidos, estadísticas en vivo, streaming). Se encuentra en **Fase Alpha** (Q3 2026) con 10 sprints completados (SB-001 a SB-006 + SB-004.5 + SB-014 + SB-015 + SB-016), 2 pendientes (SB-007, SB-008).

**Estado general:** El core arquitectónico está sólido. CRUD completo implementado para clubs, categorías, equipos, jugadores, temporadas, planteles y partidos. SB-016 implementó el módulo Match con 14 reglas de negocio, 6 estados con transiciones centralizadas, datasource en memoria, providers Riverpod y 35 tests unitarios (23 nuevos). 0 errores, 0 warnings, 35/35 tests pasando.

---

## 2. Arquitectura

| Aspecto | Estado | Detalle |
|---------|--------|---------|
| **Clean Architecture** | ✅ Implementada | 3 capas por feature: domain (Dart puro), data (implementaciones), presentation (Flutter + Riverpod). Domain nunca importa Flutter. |
| **Feature First** | ✅ Implementado | 12 features organizadas por funcionalidad, cada una con barrel files propios. |
| **Riverpod 2.x** | ✅ Implementado | Providers tipados. AsyncNotifier para CRUD con `ref.invalidateSelf()`. Providers globales en `core/providers/`. |
| **GoRouter 16.x** | ✅ Implementado | `StatefulShellRoute.indexedStack` con 9 branches. 25+ rutas. Sub-rutas anidadas para jerarquía Club→Categoría→Equipo, Temporadas→Planteles y Partidos→Detalle/Formulario. |
| **Material 3** | ✅ Implementado | `colorSchemeSeed` con paleta personalizada. Tema claro/oscuro automático. |
| **Design Tokens** | ✅ Completos | AppColors, AppTypography (Inter), AppSpacing (8 tokens 4px-64px), AppRadius (6 tokens), AppShadows (3 niveles), AppDuration (6 tokens). |
| **Dio + Interceptors** | ✅ Implementado | 4 interceptores: Auth, Error, Logger, Retry. |
| **Config multi-entorno** | ✅ Implementado | Flavors dev/stg/prod con URLs diferenciadas. |
| **Shared Widgets** | ✅ 12 widgets | SBAppBar, SBAvatar, SBButton, SBCard, SBChip, SBDivider, SBInput, SBLoading, SBLogo, SBScaffold, SBConfirmDialog, SBFormSection, SBEmptyState, AppShell. |
| **Local Database (Drift)** | ❌ Pendiente | SB-007. Actualmente todo en memoria. |
| **Auth** | ⚠️ Parcial | LoginPage con botón mock. Sin guard de rutas, sin token persistente. |
| **Tests** | ✅ Implementados | 35 tests unitarios (12 tournaments + 23 matches). Todos pasando. |
| **AI Governance** | ✅ Incorporado | 12 archivos normativos en raíz (`AGENTS.md`, `AI_MEMORY.md`, `CONTEXT.md`, `SPRINT_TEMPLATE.md`, `SCOPE.md`, `RULES.md`, etc.). Ver `docs/AI_GOVERNANCE_INDEX.md`. |

---

## 3. Features Implementadas

| Feature | Capa Domain | Capa Data | Capa UI | CRUD | Estado |
|---------|-------------|-----------|---------|------|--------|
| **Splash** | — | — | SplashPage ✅ | — | Completo |
| **Authentication** | ✅ User, AuthUser, Role, Notification, Subscription, AuthRepository, Login/Logout UseCases | ⚠️ AuthRemoteDataSource (abstract), AuthUserModel, AuthRepositoryImpl (todo null) | ⚠️ LoginPage (solo botón, sin campos reales) | ❌ | Parcial |
| **Home (Dashboard)** | — | — | ✅ InicioPage con cards resumen + acceso rápido | — | Completo |
| **Clubs** | ✅ Club | ✅ ClubMemoryDataSource, MockClubs, ClubRepositoryImpl | ✅ ClubesPage (lista+search), ClubDetailPage, ClubFormPage | ✅ CRUD | Completo |
| **Categories** | ✅ Category | ✅ CategoryMemoryDataSource, MockCategories, CategoryRepositoryImpl | ✅ CategoryDetailPage, CategoryFormPage, CategoryForm | ✅ CRUD | Completo (SB-004.5) |
| **Equipos/Teams** | ✅ Team (con categoryId) | ✅ TeamMemoryDataSource, MockTeams, TeamRepositoryImpl | ✅ EquiposPage (standalone), TeamDetailPage, TeamFormPage, TeamForm | ✅ CRUD | Completo |
| **Players** | ✅ Person, Player, PlayerPosition, PlayerStatus, DominantHand | ✅ PersonMemoryDataSource, PlayerMemoryDataSource, MockPersons, MockPlayers, PersonRepositoryImpl, PlayerRepositoryImpl | ✅ PlayersPage (búsqueda, FAB), PlayerDetailPage (perfil completo), PlayerFormPage (crear/editar), PlayerForm | ✅ CRUD completo con composición Person+Player | Completo (SB-005) |
| **Matches** | ✅ Match, MatchStatus, MatchRules, MatchRepository | ✅ MatchMemoryDataSource, MockMatches (8), MatchRepositoryImpl | ✅ MatchListPage, MatchFormPage, MatchDetailPage, CancelMatchDialog, RescheduleMatchDialog | ✅ CRUD completo con reglas, transiciones, filtros | Completo (SB-016) |
| **Live** | — | — | ⚠️ EnVivoPage (placeholder "Próximamente") | — | Placeholder |
| **Streaming** | — | — | ⚠️ StreamingPage (placeholder en inglés) | — | Placeholder |
| **Tournaments** | ✅ Season, Roster, RosterMembership, Competition, Tournament | ✅ Memory data sources, mocks y repositories | ✅ Listado/detalle/formularios de temporadas y planteles + sección en TeamDetailPage | ✅ CRUD con bajas lógicas y validaciones | Completo (SB-006) |
| **Profile** | — | — | ⚠️ PerfilPage (placeholder "Próximamente") | — | Placeholder |
| **Settings** | — | — | ⚠️ SettingsPage (placeholder en inglés) | — | Placeholder |

---

## 4. Estructura Actual del Proyecto

```
lib/
├── main.dart                          # Entry point
├── app/app.dart                       # MaterialApp.router
├── core/
│   ├── config/                        # AppConfig, flavors, environments
│   ├── errors/                        # Jerarquía AppException
│   ├── l10n/                          # app_localizations.dart
│   ├── network/                       # Dio client + 4 interceptors
│   ├── providers/                     # core_providers (auth, theme, locale)
│   ├── router/                        # app_router.dart + app_routes.dart
│   └── theme/                         # AppColors, AppTypography, AppSpacing, etc.
├── features/
│   ├── authentication/                # Domain+Data+UI (login mock)
│   ├── clubs/                         # Domain+Data+UI (CRUD completo: club/category/team)
│   │   ├── data/                      # datasources/, mock/, repositories/, data.dart
│   │   ├── domain/                    # entities/, repositories/, domain.dart
│   │   └── presentation/              # pages/, providers/, widgets/
│   ├── equipos/                       # EquiposPage standalone
│   ├── home/                          # InicioPage (dashboard)
│   ├── live/                          # EnVivoPage (placeholder)
│   ├── matches/                       # Domain+Data+UI (CRUD completo)
│   ├── players/                       # Domain+Data+UI (solo lectura)
│   ├── profile/                       # PerfilPage (placeholder)
│   ├── settings/                      # SettingsPage (placeholder inglés)
│   ├── splash/                        # SplashPage
│   ├── streaming/                     # StreamingPage (placeholder inglés)
│   └── tournaments/                   # Domain+Data+UI (CRUD: seasons, rosters, memberships)
└── shared/widgets/                    # 14 widgets reutilizables (SB*)
```

---

## 5. Jerarquía de Navegación

```
/ (splash) → /login → StatefulShellRoute (9 branches)
├── /inicio (Dashboard)
├── /clubes (Lista)
│   ├── /clubes/new (Crear)
│   └── /clubes/:id (Detalle)
│       ├── /edit (Editar)
│       ├── /categorias/new (Crear)
│       └── /categorias/:categoryId
│           ├── /edit
│           ├── /equipos/new
│           └── /equipos/:teamId
│               ├── /edit
│               ├── /planteles/nuevo
│               ├── /planteles/:rosterId
│               └── (futuro /jugadores/:playerId)
├── /equipos (Lista plana standalone)
├── /partidos (Lista)
│   ├── /partidos/nuevo (Crear)
│   └── /partidos/:matchId (Detalle)
│       └── /editar
├── /temporadas (Lista)
│   ├── /temporadas/nueva
│   └── /temporadas/:seasonId
│       └── /editar
├── /en-vivo (Placeholder)
├── /jugadores (Lista con búsqueda)
└── /perfil (Placeholder)
Rutas standalone: /streaming/:id, /configuracion
```

---

## 6. Datos Mock

| Entidad | Cantidad | Detalle |
|---------|----------|---------|
| Clubs | 5 | SBC, CABA, ADC, CSDR, SMB |
| Categories | 7 | Distribuidas en los 5 clubs |
| Teams | 6 | Con categoryId vinculado |
| Players | 8 | Con Person, posiciones, dorsal, altura, peso, mano dominante, estado |
| Matches | 8 | Partidos en 2 temporadas, 6 estados distintos (draft, scheduled, postponed, cancelled, completed) |
| Seasons | 2 | 2026 (activa), 2025 (archivada) |
| Rosters | 5 | 3 activos para SBC, 1 para CABA, 1 para ADC |
| RosterMemberships | 9 | Distribuidas en los 5 rosters, incluyendo 1 baja histórica |

---

## 7. Pendientes (Sprints Alpha Restantes)

| Sprint | Prioridad | Dependencias | Esfuerzo estimado | Estado |
|--------|-----------|-------------|-------------------|--------|
| **SB-005: Players CRUD** | 🔴 Alta | SB-004.5 | 1 sprint | ✅ Completado |
| **SB-014: Seasons & Rosters** | 🔴 Alta | SB-005 | 1 sprint | ✅ Completado |
| **SB-015: Hardening** | 🟡 Media | SB-014 | 1 sprint | ✅ Completado |
| **SB-016: Match CRUD** | 🔴 Alta | SB-014, SB-015 | 1 sprint | ✅ Completado |
| **SB-007: Local Database** | 🟡 Media | SB-005, SB-014 (entities) | 2 sprints | 📝 Pendiente |
| **SB-008: Auth** | 🔴 Alta | SB-003 | 2 sprints | 📝 Pendiente |

---

## 8. Problemas Conocidos

| # | Problema | Severidad | Impacto |
|---|----------|-----------|---------|
| 1 | `Match` (entidad) colisiona con `dart:core` `Match` | 🟢 Bajo | Nombre local prevalece. Sin impacto real. |
| 2 | `AuthUser` no extiende `Equatable` | 🟡 Medio | Inconsistencia con el resto del dominio |
| 3 | `Notification` choca con `dart:core` Notification | 🟡 Medio | Puede causar conflictos de compilación |
| 4 | ~~`playersProvider` es FutureProvider (solo lectura)~~ | ~~🟡 Medio~~ | ✅ Migrado a AsyncNotifier en SB-005 |
| 5 | EquiposPage standalone no refleja jerarquía Club→Categoría | 🟢 Bajo | Deuda técnica documentada (DL-034) |
| 6 | Features en inglés (players, settings, streaming) | 🟢 Bajo | Inconsistencia con el estándar español |
| 7 | 39 infos de estilo en flutter analyze | 🟢 Bajo | Deuda técnica (prefer_const, use_super_parameters, deprecated_member_use, etc.) |
| 8 | `cupertino_icons`, `flutter_svg`, `shared_preferences`, `intl` sin uso | 🟢 Bajo | Dependencias muertas |

---

## 9. Riesgos

| # | Riesgo | Probabilidad | Impacto | Mitigación |
|---|--------|-------------|---------|-----------|
| R1 | Drift offline-first más complejo de lo estimado | Media | Alto | Prototipo temprano en SB-007 |
| R2 | Sin tests desde el inicio → deuda técnica creciente | Alta | Medio | Agregar tests unitarios para dominio en SB-005 |
| R3 | Sin auth → features expuestas sin protección | Alta | Alto | Implementar auth provider en SB-008 |
| R4 | Datos en memoria se pierden al reiniciar | Alta | Medio | Aceptable para Alpha, migrar a Drift en SB-007 |
| R5 | Match/dart:core collision puede escalar | Baja | Bajo | Nombre local prevalece sobre core. |

---

## 10. Dependencias entre Próximos Sprints

```
SB-004.5 (Domain Refactor) [COMPLETADO]
  └── SB-005 (Players CRUD) [COMPLETADO]
        └── SB-014 (Seasons & Rosters) [COMPLETADO]
              ├── Depende de: Players CRUD, Team entity
              └── Habilita: pertenencia temporal de jugadores a equipos
                    │
                    ├── SB-013 (Matches CRUD) [FUTURO]
                    │     └── Depende de: RosterMembership (alineaciones)
                    │
                    ├── SB-007 (Local Database) [FUTURO]
                    │     └── Depende de: Domain entities estables
                    │
                    └── SB-008 (Auth) [FUTURO]
                          └── Independiente
```

---

## 11. Stack Tecnológico Actual

| Componente | Tecnología | Versión |
|-----------|-----------|---------|
| Lenguaje | Dart | 3.7+ |
| Framework | Flutter | 3.x |
| Estado | Riverpod | 2.6.1 |
| Routing | GoRouter | 16.0.0 |
| HTTP | Dio | 5.9.0 |
| Fuentes | Google Fonts (Inter) | 6.3.0 |
| Diseño | Material Design 3 | — |
| Linting | flutter_lints | 6.0.0 |
| DB Local | Drift (pendiente) | — |
| Tests | flutter_test (0% cobertura) | — |

---

## 12. Sprint Anterior: SB-005 — Players CRUD (Completado)

SB-005 se completó exitosamente.

**Resultados clave:**
1. ✅ Modelo Person+Player con composición
2. ✅ CRUD completo con baja lógica
3. ✅ `playersProvider` migrado a AsyncNotifier
4. ✅ TeamDetailPage conectado con navegación real a creación y detalle de jugadores
5. ✅ 0 errores, 0 warnings

## 13. Sprint Anterior: SB-014 — Seasons & Rosters (Completado)

Ver `docs/SB-014_REPORT.md` para detalles.

**Resultados clave:**
1. ✅ Entidades Season, Roster, RosterMembership con validaciones de dominio
2. ✅ CRUD completo con bajas lógicas (soft delete en membresías)
3. ✅ Reglas de negocio: fechas, duplicados, estados bloqueantes
4. ✅ Navegación completa: /temporadas, /planteles anidados en equipos
5. ✅ TeamDetailPage con sección de planteles
6. ✅ `Player.teamId` marcado como TRANSITIONAL
7. ✅ `flutter analyze`: 0 errores, 0 warnings
8. ✅ `flutter test`: 9/9 tests pasando
9. ✅ 28 archivos creados, 5 modificados

## 14. Sprint Anterior: SB-015 — Documentación y Correcciones (Completado)

Ver `docs/SB-015_REPORT.md` para detalles.

**Resultados clave:**
1. ✅ Corregidos deprecated `withOpacity` → `.withValues(alpha:)` en season_list_page y season_detail_page
2. ✅ Eliminado `home_page.dart` (dead code, sin imports activos)
3. ✅ `dart format .` — 16 archivos formateados
4. ✅ `flutter analyze` — 0 errors, 0 warnings (34 infos)
5. ✅ `flutter test` — 9/9 tests pasando
6. ✅ ROADMAP.md actualizado con SB-014 real + Beta re-numerado
7. ✅ DECISION_LOG.md: DL-038 (RosterRules) y DL-039 (Season autónoma) agregados
8. ✅ DOMAIN_MODEL.md: Season ✅, tabla §12.3 actualizada
9. ✅ MVP_SUCCESS_CRITERIA.md: MVP-06 ✅, MVP-09 ⚡
10. ✅ AI Governance Pack incorporado (12 archivos normativos en raíz)
11. ✅ docs/AI_GOVERNANCE_INDEX.md creado
12. ✅ docs/SB-015_REPORT.md generado

## 15. Sprint Actual: SB-016 — Partidos y Programación Básica (Completado)

Ver `docs/SB-016_REPORT.md` para detalles.

**Resultados clave:**
1. ✅ Entidad Match con 14 campos y MatchStatus enum (6 estados)
2. ✅ MatchRules con 14 reglas de negocio centralizadas
3. ✅ MatchRepository con 10 operaciones (CRUD + consultas)
4. ✅ MatchMemoryDataSource con persistencia en memoria defensiva
5. ✅ 8 mocks coherentes con clubs/teams/temporadas existentes
6. ✅ Providers reactivos con AsyncNotifier y 6 providers derivados
7. ✅ MatchListPage con filtros por temporada, estado y equipo
8. ✅ MatchFormPage con creación/edición y date/time pickers
9. ✅ MatchDetailPage con acciones según estado + placeholders futuros
10. ✅ CancelMatchDialog y RescheduleMatchDialog
11. ✅ Navegación completa: /partidos, /partidos/nuevo, /partidos/:id, /partidos/:id/editar
12. ✅ 23 tests nuevos (35 total), todos pasando
13. ✅ 0 errors, 0 warnings (39 infos)
14. ✅ Dead code eliminado: 7 entidades legacy + partidos_page.dart

## 15. Gobernanza para agentes IA

| Aspecto | Detalle |
|---------|---------|
| **Fecha de incorporación** | 2026-07-28 |
| **Archivos creados** | 12 en raíz + `docs/AI_GOVERNANCE_INDEX.md` + `docs/AI_GOVERNANCE_INSTALLATION_REPORT.md` |
| **Fuente operativa principal** | `AGENTS.md` — todo agente debe leerlo antes de modificar cualquier archivo |
| **Memoria persistente** | `AI_MEMORY.md` — contiene decisiones consolidadas, estado completado y pendientes |
| **Plantilla oficial** | `SPRINT_TEMPLATE.md` — debe usarse al abrir todo nuevo sprint |
| **Regla** | Los agentes deben leer esta estructura completa antes de cada sprint, siguiendo el orden definido en `docs/AI_GOVERNANCE_INDEX.md` |

## 16. DS-001 — Design System Foundations

- Foundations semánticas y temas Material 3 light/dark implementados en
  `lib/core/design_system/`.
- 16 componentes base y catálogo interno en `/internal/design-system`.
- `AppTheme` conserva compatibilidad delegando en `SbTheme`.
- Adopción incremental: no se migraron páginas ni reglas de negocio.
- Tests específicos cubren temas, tokens, estados, responsive y catálogo.

## 17. Sprint Recomendado: SB-017 — Convocatorias (MatchCall)

**Objetivo:** Implementar el módulo de Convocatoria para seleccionar jugadores de un roster para un partido específico, cerrando el ciclo de preparación pre-partido.

**Dependencias:** SB-016 (Match CRUD), SB-014 (RosterMembership)

**Entregables esperados:**
- Entidad MatchCall con estados (draft, confirmed, locked)
- MatchCallEntry para jugadores convocados
- Selección de jugadores desde RosterMembership activos
- Reglas de negocio: no duplicados, no sin membresía, no locked, cupo máximo
- UI en MatchDetailPage (reemplazar placeholder)
- Tests unitarios para reglas de convocatoria

**Estado:** Implementado en `feature/sb-017-convocations`. La validación
Flutter queda pendiente de ejecución en un entorno con el SDK disponible.

---

*Este documento es un snapshot del estado actual del proyecto. Se actualiza al inicio de cada sprint.*

## 18. SB-019 — Live Match Events

- Proyección pública inmutable desde `ControlTableSession` y `MatchEvent`.
- Snapshot conserva nombres y dorsales capturados por SB-018; no consulta
  roster vivo ni `Player.teamId`.
- Reconciliación por `sourceSequence`, secuencia pública compacta, deduplicación
  y detección de gaps.
- Pantalla de solo lectura en `/partidos/:matchId/en-vivo`.
- Persistencia remota y WebSocket continúan fuera de alcance.
# Actualización SB-020 — Remote Sync

SB-020 agrega Remote Sync sobre el feed público de SB-019 mediante schema
`v1`, outbox idempotente, cursor, reconciliación, retry determinista y un
remoto simulado. El feed local continúa siendo la fuente de verdad y la Mesa
de Control no recibe mutaciones desde sincronización.
# Actualización SB-020 — Remote Sync

SB-020 agrega Remote Sync sobre el feed público de SB-019 mediante schema
`v1`, outbox idempotente, cursor, reconciliación, retry determinista y un
remoto simulado. El feed local continúa siendo la fuente de verdad y la Mesa
de Control no recibe mutaciones desde sincronización.
