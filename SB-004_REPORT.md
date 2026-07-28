# SB-004 — Gestión Deportiva del Club

**Sprint:** SB-004  
**Fecha:** 2026-07-28  
**Estado:** ✅ Completado  

---

## Resumen Ejecutivo

Se transformó `ClubDetailPage` en el centro de gestión deportiva del club. Ahora muestra los equipos del club con capacidad para crear, editar, eliminar y ver detalle de cada uno. Se creó `TeamDetailPage` que muestra información del equipo (nombre, categoría, rama, club, cantidad de jugadores) más la lista de jugadores asociados con botón "Agregar Jugador" (placeholder para SB-005).

Se agregaron los campos `category` (categoría) y `branch` (rama) a la entidad `Team` para soportar la clasificación deportiva de equipos. Se creó el `TeamListNotifier` (AsyncNotifier) análogo al `ClubListNotifier` de SB-003 para operaciones CRUD con auto-refresh.

---

## Archivos Creados

| # | Archivo | Propósito |
|---|---------|-----------|
| 1 | `lib/features/clubs/presentation/widgets/team_form.dart` | Formulario reutilizable de Team con `GlobalKey<TeamFormState>` que expone `save(clubId): Team?` |
| 2 | `lib/features/clubs/presentation/pages/team_form_page.dart` | Página de formulario para crear o editar equipo (recibe `clubId` obligatorio + `teamId` opcional) |
| 3 | `lib/features/clubs/presentation/pages/team_detail_page.dart` | Página de detalle de equipo con info, lista de jugadores, botón "Agregar Jugador" y acciones editar/eliminar |

---

## Archivos Modificados

| # | Archivo | Cambio |
|---|---------|--------|
| 1 | `lib/features/clubs/domain/entities/team.dart` | Agregados campos `category` y `branch` (String?) para clasificación deportiva |
| 2 | `lib/features/clubs/data/mock/mock_teams.dart` | Agregados valores `category` y `branch` a los 6 equipos mock |
| 3 | `lib/features/clubs/presentation/providers/club_providers.dart` | Agregado `TeamListNotifier` (AsyncNotifier) con `teamListProvider`; eliminado `teamsProvider` (FutureProvider) |
| 4 | `lib/features/clubs/presentation/pages/club_detail_page.dart` | Agregada sección "Equipos" con listado, botón "Agregar", editar/eliminar por equipo y navegación a detalle |
| 5 | `lib/core/router/app_router.dart` | Agregadas importaciones de `TeamDetailPage` y `TeamFormPage`; anidadas sub-rutas de equipos bajo `/clubes/:id/` |
| 6 | `lib/features/home/presentation/pages/inicio_page.dart` | Cambiado `ref.watch(teamsProvider)` → `ref.watch(teamListProvider)` |
| 7 | `lib/features/clubs/presentation/pages/clubes_page.dart` | Cambiado `ref.watch(teamsProvider)` → `ref.watch(teamListProvider)` |
| 8 | `lib/features/equipos/presentation/pages/equipos_page.dart` | Cambiado `ref.watch(teamsProvider)` → `ref.watch(teamListProvider)` |
| 9 | `lib/features/players/presentation/pages/players_page.dart` | Cambiado `ref.watch(teamsProvider)` → `ref.watch(teamListProvider)` |
| 10 | `lib/features/matches/presentation/pages/partidos_page.dart` | Cambiado `ref.watch(teamsProvider)` → `ref.watch(teamListProvider)` |

---

## Nuevos Componentes

### TeamForm (reutilizable)
- `lib/features/clubs/presentation/widgets/team_form.dart`
- `StatefulWidget` con `TeamFormState` público que expone `save(clubId): Team?`
- Maneja internamente 4 `TextEditingController` (name, shortName, category, branch)
- Recibe `initialTeam` opcional para modo edición
- `clubId` se recibe como parámetro en `save()` (se asigna desde la página que crea el formulario)
- Validaciones: nombre obligatorio + mínimo 2 caracteres
- Usa `SBInput`, `SBFormSection`

### TeamListNotifier
- `lib/features/clubs/presentation/providers/club_providers.dart`
- `AsyncNotifier<List<Team>>` que reemplaza al `teamsProvider` (FutureProvider)
- `build()`: carga la lista desde `TeamRepository.getAll()`
- `createTeam(Team)`: persiste e invalida → refresca la lista
- `updateTeam(Team)`: persiste e invalida
- `deleteTeam(String)`: elimina e invalida

---

## Nuevas Rutas

| Ruta | Página | Props |
|------|--------|-------|
| `/clubes/:clubId/equipos/new` | `TeamFormPage` | `clubId` + `teamId: null` (creación) |
| `/clubes/:clubId/equipos/:teamId` | `TeamDetailPage` | `clubId` y `teamId` desde `pathParameters` |
| `/clubes/:clubId/equipos/:teamId/edit` | `TeamFormPage` | `clubId` + `teamId` (edición) |

Todas anidadas bajo el `StatefulShellBranch` de Clubes, preservando App Shell.

---

## Casos de Uso Implementados

| Caso de uso | Flujo | Estado |
|-------------|-------|--------|
| **Ver equipos del club** | `ClubDetailPage` → sección "Equipos (N)" con tarjetas | ✅ |
| **Crear equipo** | Botón "Agregar" → `TeamFormPage` (vacío, con `clubId`) → `TeamListNotifier.createTeam()` → pop + refresh | ✅ |
| **Ver detalle del equipo** | Tap en tarjeta → `TeamDetailPage` (nombre, categoría, rama, club, jugadores) | ✅ |
| **Editar equipo** | Icono editar en tarjeta o en detalle → `TeamFormPage` (precargado) → `TeamListNotifier.updateTeam()` → pop + refresh | ✅ |
| **Eliminar equipo** | Icono eliminar en tarjeta o en detalle → `SBConfirmDialog` → `TeamListNotifier.deleteTeam()` → refresh | ✅ |
| **Ver jugadores del equipo** | `TeamDetailPage` → lista de jugadores filtrada por `teamId` desde `playersProvider` | ✅ |
| **Agregar Jugador (placeholder)** | Botón en `TeamDetailPage` → SnackBar "próximamente" | ✅ |

---

## Resultado de `flutter analyze`

```
Analyzing StreamBasquet_Flutter_V1...

30 issues found. (0 errores, 0 warnings, 30 infos)
```

Mismas 30 infos pre-existentes de Sprints anteriores. Ninguna introducida por SB-004.

---

## Notas Técnicas

- Se agregaron `category` y `branch` a la entidad `Team` porque `TeamDetailPage` debe mostrar "Categoría" y "Rama" según especificación. Estos campos son `String?` y opcionales para no romper datos existentes.
- El `TeamForm` recibe el `clubId` como parámetro en `save()` en lugar de como campo del formulario, porque el club es conocido del contexto (ClubDetailPage).
- Los 6 equipos mock existentes se actualizaron con valores de `category` y `branch`.
- `teamsProvider` (FutureProvider) fue reemplazado por `teamListProvider` (AsyncNotifierProvider) para habilitar CRUD con auto-refresh, análogo al patrón de Clubes en SB-003.

---

## Riesgos Pendientes

| # | Riesgo | Estado |
|---|--------|--------|
| 1 | **Agregar Jugador es placeholder** | Botón existe pero muestra SnackBar. Se implementará en SB-005 con CRUD de jugadores. |
| 2 | **PlayerProvider sin CRUD** | `playersProvider` es FutureProvider de solo lectura. Futuro sprint debería migrarse a AsyncNotifier. |
| 3 | **EquiposPage standalone no usa CRUD** | `equipos_page.dart` sigue siendo solo lectura (usa `teamListProvider` pero sin acciones). Queda como deuda para unificar en sprint futuro. |

---

## Próximo Sprint Recomendado

**SB-005 — Gestión de Jugadores (CRUD MVP)**

Objetivos sugeridos:
1. Crear `PlayerForm` y `PlayerFormPage` (CRUD completo de jugadores)
2. Convertir botón "Agregar Jugador" en `TeamDetailPage` en navegación funcional
3. Agregar selector de equipo en formulario de jugador
4. Migrar `playersProvider` a `PlayerListNotifier` (AsyncNotifier) con CRUD
5. Unificar `equipos_page.dart` con `club_providers.dart` o migrar a `teamListProvider` con acciones
