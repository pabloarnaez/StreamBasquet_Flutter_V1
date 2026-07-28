# SB-002 — Providers + UI Integration

**Sprint:** SB-002  
**Fecha:** 2026-07-28  
**Estado:** ✅ Completado  

---

## Objetivo

Conectar toda la UI existente con la capa Repository mediante Riverpod, eliminando placeholders "Próximamente" y mostrando datos mock reales en las 5 pantallas principales del MVP.

---

## Resumen de cambios

### 1. SBEmptyState (nuevo widget)
- `lib/shared/widgets/empty_state/sb_empty_state.dart`
- Widget reutilizable que muestra icono, mensaje y botón de acción opcional.

### 2. Providers Riverpod

| Provider | Archivo | Tipo |
|---|---|---|
| `clubRepositoryProvider` | `clubs/presentation/providers/club_providers.dart` | `Provider<ClubRepository>` |
| `teamRepositoryProvider` | `clubs/presentation/providers/club_providers.dart` | `Provider<TeamRepository>` |
| `clubsProvider` | `clubs/presentation/providers/club_providers.dart` | `FutureProvider<List<Club>>` |
| `teamsProvider` | `clubs/presentation/providers/club_providers.dart` | `FutureProvider<List<Team>>` |
| `playerRepositoryProvider` | `players/presentation/providers/player_providers.dart` | `Provider<PlayerRepository>` |
| `playersProvider` | `players/presentation/providers/player_providers.dart` | `FutureProvider<List<Player>>` |
| `matchRepositoryProvider` | `matches/presentation/providers/match_providers.dart` | `Provider<MatchRepository>` |
| `matchesProvider` | `matches/presentation/providers/match_providers.dart` | `FutureProvider<List<Match>>` |

Cada provider crea su `MemoryDataSource` e `RepositoryImpl` internamente (singleton vía Riverpod).

### 3. Pantallas conectadas

| Página | Archivo | Funcionalidad |
|---|---|---|
| **Dashboard** (Inicio) | `inicio_page.dart` | Tarjetas de resumen con totales + botones de acceso rápido a cada sección |
| **Clubes** | `clubes_page.dart` | Lista con búsqueda por nombre/ciudad/país, muestra cantidad de equipos por club, loading y empty states |
| **Equipos** | `equipos_page.dart` | Lista con búsqueda por nombre/alias, muestra club asociado, loading y empty states |
| **Jugadores** | `players_page.dart` | Lista con búsqueda por nombre/posición/dorsal, muestra posición y equipo, loading y empty states |
| **Partidos** | `partidos_page.dart` | Lista con búsqueda por equipos/estado, muestra fecha formateada, indicador de estado (Programado/En Vivo/Finalizado/Cancelado), botón "Ver Partido", loading y empty states |

### 4. Navegación
- Dashboard usa `context.go(AppRoutes.xxx)` para saltar a cada sección
- GoRouter preserva el estado del shell (bottom navigation)

---

## Conflictos conocidos

### Match / dart:core
- **Archivo:** `lib/features/matches/domain/entities/match.dart`
- **Problema:** La entidad `Match` colisiona con `Match` de `dart:core` (usado por `RegExp`).
- **Impacto actual:** Mitigado — en `match_providers.dart` se importa la entidad directamente y Dart resuelve correctamente porque las importaciones locales tienen prioridad sobre `dart:`. En `partidos_page.dart` no se importa la entidad directamente; el tipo fluye desde el provider sin conflicto.
- **Riesgo futuro:** Si un archivo necesita tanto la entidad `Match` como `RegExp`, se requiere usar `import '...' as` o `hide Match`.
- **Solución recomendada:** Renombrar la entidad (ej. `BasketballMatch`, `GameMatch`) en un sprint futuro.

---

## Archivos modificados/creados

| Archivo | Acción |
|---|---|
| `lib/shared/widgets/empty_state/sb_empty_state.dart` | ✅ Creado |
| `lib/features/clubs/presentation/providers/club_providers.dart` | ✅ Creado |
| `lib/features/players/presentation/providers/player_providers.dart` | ✅ Creado |
| `lib/features/matches/presentation/providers/match_providers.dart` | ✅ Creado |
| `lib/features/home/presentation/pages/inicio_page.dart` | ✅ Modificado |
| `lib/features/clubs/presentation/pages/clubes_page.dart` | ✅ Modificado |
| `lib/features/equipos/presentation/pages/equipos_page.dart` | ✅ Modificado |
| `lib/features/players/presentation/pages/players_page.dart` | ✅ Modificado |
| `lib/features/matches/presentation/pages/partidos_page.dart` | ✅ Modificado |

---

## Pendiente para SB-003
- Detalle de club (lista de equipos del club)
- Detalle de equipo (lista de jugadores del equipo)
- Detalle de partido (alineaciones, eventos, estadísticas)
- Perfil de jugador
- Navegación a detalles desde las listas
