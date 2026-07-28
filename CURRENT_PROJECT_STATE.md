# Stream Básquet — Estado Actual del Proyecto

**Fecha:** 2026-07-28  
**Versión del documento:** 1.1  
**Propósito:** Diagnóstico completo del proyecto. Actualizado durante SB-014 (Temporadas y Planteles).

---

## 1. Resumen Ejecutivo

Stream Básquet es una plataforma Flutter para gestión integral del básquet (clubes, equipos, jugadores, partidos, estadísticas en vivo, streaming). Se encuentra en **Fase Alpha** (Q3 2026) con 8 sprints planificados (SB-001 a SB-008), de los cuales **7 están completados** (SB-001 a SB-006 + SB-004.5 + SB-005).

**Estado general:** El core arquitectónico está sólido. CRUD completo implementado para clubs, categorías, equipos y jugadores; SB-014 agrega temporadas, planteles y membresías temporales. La validación de SB-014 está pendiente porque Flutter no está disponible en el entorno de implementación; se conservan como antecedente, no como resultado actual, los últimos resultados documentados de análisis.

---

## 2. Arquitectura

| Aspecto | Estado | Detalle |
|---------|--------|---------|
| **Clean Architecture** | ✅ Implementada | 3 capas por feature: domain (Dart puro), data (implementaciones), presentation (Flutter + Riverpod). Domain nunca importa Flutter. |
| **Feature First** | ✅ Implementado | 12 features organizadas por funcionalidad, cada una con barrel files propios. |
| **Riverpod 2.x** | ✅ Implementado | Providers tipados. AsyncNotifier para CRUD con `ref.invalidateSelf()`. Providers globales en `core/providers/`. |
| **GoRouter 16.x** | ✅ Implementado | `StatefulShellRoute.indexedStack` con 6 branches. 12+ rutas públicas. Sub-rutas anidadas para jerarquía Club→Categoría→Equipo. |
| **Material 3** | ✅ Implementado | `colorSchemeSeed` con paleta personalizada. Tema claro/oscuro automático. |
| **Design Tokens** | ✅ Completos | AppColors, AppTypography (Inter), AppSpacing (8 tokens 4px-64px), AppRadius (6 tokens), AppShadows (3 niveles), AppDuration (6 tokens). |
| **Dio + Interceptors** | ✅ Implementado | 4 interceptores: Auth, Error, Logger, Retry. |
| **Config multi-entorno** | ✅ Implementado | Flavors dev/stg/prod con URLs diferenciadas. |
| **Shared Widgets** | ✅ 12 widgets | SBAppBar, SBAvatar, SBButton, SBCard, SBChip, SBDivider, SBInput, SBLoading, SBLogo, SBScaffold, SBConfirmDialog, SBFormSection, SBEmptyState, AppShell. |
| **Local Database (Drift)** | ❌ Pendiente | SB-007. Actualmente todo en memoria. |
| **Auth** | ⚠️ Parcial | LoginPage con botón mock. Sin guard de rutas, sin token persistente. |
| **Tests** | ⚠️ Parcial | SB-014 agrega tests unitarios de reglas de temporadas y planteles; pendientes de ejecución en un entorno con Flutter. |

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
| **Matches** | ✅ Match, Event, Statistic, Lineup, Coach, Referee, Venue | ✅ MatchMemoryDataSource, MockMatches, MatchRepositoryImpl | ⚠️ PartidosPage (solo lectura) | ❌ Solo lectura | Pendiente CRUD (SB-013) |
| **Live** | — | — | ⚠️ EnVivoPage (placeholder "Próximamente") | — | Placeholder |
| **Streaming** | — | — | ⚠️ StreamingPage (placeholder en inglés) | — | Placeholder |
| **Tournaments** | ✅ Season, Roster, RosterMembership, Competition, Tournament | ✅ Memory data sources, mocks y repositories | ✅ Listado/detalle/formularios de temporadas y planteles | ✅ CRUD con bajas lógicas | Implementado (SB-014) |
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
│   ├── matches/                       # Domain+Data+UI (solo lectura)
│   ├── players/                       # Domain+Data+UI (solo lectura)
│   ├── profile/                       # PerfilPage (placeholder)
│   ├── settings/                      # SettingsPage (placeholder inglés)
│   ├── splash/                        # SplashPage
│   ├── streaming/                     # StreamingPage (placeholder inglés)
│   └── tournaments/                   # Domain only
└── shared/widgets/                    # 14 widgets reutilizables (SB*)
```

---

## 5. Jerarquía de Navegación

```
/ (splash) → /login → StatefulShellRoute (6 branches)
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
│               └── (futuro /jugadores/:playerId)
├── /equipos (Lista plana standalone)
├── /partidos (Lista)
├── /en-vivo (Placeholder)
└── /perfil (Placeholder)
Rutas standalone: /jugadores, /streaming/:id, /configuracion
```

---

## 6. Datos Mock

| Entidad | Cantidad | Detalle |
|---------|----------|---------|
| Clubs | 5 | SBC, CABA, ADC, CSDR, SMB |
| Categories | 7 | Distribuidas en los 5 clubs |
| Teams | 6 | Con categoryId vinculado |
| Players | 8 | Con Person, posiciones, dorsal, altura, peso, mano dominante, estado |
| Matches | 3 | Partidos programados entre equipos mock |

---

## 7. Pendientes (Sprints Alpha Restantes)

| Sprint | Prioridad | Dependencias | Esfuerzo estimado | Estado |
|--------|-----------|-------------|-------------------|--------|
| **SB-005: Players CRUD** | 🔴 Alta | SB-004.5 | 1 sprint | ✅ Completado |
| **SB-007: Local Database** | 🟡 Media | SB-005 (entities) | 2 sprints | 📝 Pendiente |
| **SB-008: Auth** | 🔴 Alta | SB-003, SB-006 | 2 sprints | 📝 Pendiente |

---

## 8. Problemas Conocidos

| # | Problema | Severidad | Impacto |
|---|----------|-----------|---------|
| 1 | `Match` (entidad) colisiona con `dart:core` `Match` | 🟡 Medio | Requiere `import '...' as` o renombrar |
| 2 | `AuthUser` no extiende `Equatable` | 🟡 Medio | Inconsistencia con el resto del dominio |
| 3 | `Notification` choca con `dart:core` Notification | 🟡 Medio | Puede causar conflictos de compilación |
| 4 | ~~`playersProvider` es FutureProvider (solo lectura)~~ | ~~🟡 Medio~~ | ✅ Migrado a AsyncNotifier en SB-005 |
| 5 | EquiposPage standalone no refleja jerarquía Club→Categoría | 🟢 Bajo | Deuda técnica documentada (DL-034) |
| 6 | Features en inglés (players, settings, streaming) | 🟢 Bajo | Inconsistencia con el estándar español |
| 7 | 30 infos de estilo en flutter analyze | 🟢 Bajo | Deuda técnica (prefer_const, use_super_parameters, etc.) |
| 8 | `cupertino_icons`, `flutter_svg`, `shared_preferences`, `intl` sin uso | 🟢 Bajo | Dependencias muertas |
| 9 | `home_page.dart` no se usa en rutas | 🟢 Bajo | Dead code |

---

## 9. Riesgos

| # | Riesgo | Probabilidad | Impacto | Mitigación |
|---|--------|-------------|---------|-----------|
| R1 | Drift offline-first más complejo de lo estimado | Media | Alto | Prototipo temprano en SB-007 |
| R2 | Sin tests desde el inicio → deuda técnica creciente | Alta | Medio | Agregar tests unitarios para dominio en SB-005 |
| R3 | Sin auth → features expuestas sin protección | Alta | Alto | Implementar auth provider en SB-008 |
| R4 | Datos en memoria se pierden al reiniciar | Alta | Medio | Aceptable para Alpha, migrar a Drift en SB-007 |
| R5 | Match/dart:core collision puede escalar | Baja | Medio | Renombrar entidad a BasketballMatch en sprint futuro |

---

## 10. Dependencias entre Próximos Sprints

```
SB-004.5 (Domain Refactor) [COMPLETADO]
  └── SB-005 (Players CRUD) [COMPLETADO]
        ├── Depende de: Person + Player entities, categoryId en Team
        └── Habilita: CRUD completo de jugadores con selector de equipo
              │
              ├── SB-013 (Matches CRUD) [FUTURO]
              │     └── Depende de: Players CRUD completo
              │
              ├── SB-007 (Local Database) [FUTURO]
              │     └── Depende de: Domain entities estables
              │
              └── SB-008 (Auth) [FUTURO]
                    └── Independiente de Players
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

SB-005 se completó exitosamente. Ver `SB-005_REPORT.md` para detalles.

**Resultados clave:**
1. ✅ Modelo Person+Player con composición (Person con datos personales, Player con datos deportivos)
2. ✅ CRUD completo con baja lógica (status: inactivo)
3. ✅ `playersProvider` migrado de FutureProvider a AsyncNotifier con `ref.invalidateSelf()`
4. ✅ PlayerForm, PlayerFormPage, PlayerDetailPage creados
5. ✅ TeamDetailPage conectado con navegación real a creación y detalle de jugadores
6. ✅ Rutas `/jugadores/nuevo`, `/jugadores/:id`, `/jugadores/:id/editar`
7. ✅ PlayersPage con búsqueda, FAB, RefreshIndicator, estados loading/error/empty
8. ✅ `flutter analyze`: 0 errores, 0 warnings

## 13. Sprint Recomendado: SB-007 — Local Database (Drift)

**Justificación:** Con las entidades de dominio estables (Club, Category, Team, Person, Player), la migración a persistencia real con Drift/SQLite es el próximo paso para dejar atrás los datos en memoria.

**Alternativas:** SB-013 (Matches CRUD) si se prioriza funcionalidad de negocio sobre infraestructura; SB-008 (Auth) si se necesita proteger rutas.

---

*Este documento es un snapshot del estado actual del proyecto. Se actualiza al inicio de cada sprint.*
