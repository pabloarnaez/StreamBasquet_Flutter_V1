# Stream Básquet — SB-014 Recovery Report

**Versión:** 1.0
**Fecha:** 2026-07-28
**Autor:** Diagnóstico automático post-intervención Codex + revisión manual

---

## 1. Estado Real del Repositorio

| Aspecto | Valor |
|---------|-------|
| **Branch actual** | `feature/sb-006-seasons-rosters` |
| **Último commit** | `9fb1dd6` — "docs(sprint): clean SB-014 markdown" |
| **Ramas locales** | `main`, `feature/sb-006-seasons-rosters` |
| **Ramas remotas** | `origin/main`, `origin/feature/sb-003-foundation` |
| **Remoto** | `origin` (sin cambios subidos desde la rama actual) |
| **Stash** | Vacío |
| **Archivos sin commit** | **89** (M) + **2** (??) |

---

## 2. Últimos Commits (HEAD~6..HEAD)

```
9fb1dd6 docs(sprint): clean SB-014 markdown
7a5f0b6 docs(sprint): add SB-014 report and traceability
7d1b6e4 test(rosters): cover membership validation
6655292 feat(rosters): integrate seasons and roster flows
933bb6e feat(rosters): enforce temporal membership rules
ec67fc4 feat: complete player domain foundation and strategic documentation
```

**Nota:** `ec67fc4` es el commit base de Codex. Mis 5 commits están encima. Todos están en la branch `feature/sb-006-seasons-rosters`, NO en `main`.

---

## 3. Archivos Modificados sin Commit (89 M + 2 ??)

### Sin seguimiento (untracked)
| Archivo | Origen |
|---------|--------|
| `docs/SB-006_REPORT.md` | Sesión reciente |
| `docs/SB-014_REPORT.md` | Sesión reciente |

### Core — Config / Network / Theme / Errors / L10n (14 archivos)
Modificados por Codex, nunca commiteados:

| Archivo | Cambio probable |
|---------|----------------|
| `lib/core/config/app_config.dart` | Constantes de entorno |
| `lib/core/config/flavors.dart` | Flavors dev/stg/prod |
| `lib/core/errors/app_exception.dart` | Jerarquía de excepciones |
| `lib/core/l10n/app_localizations.dart` | Traducciones |
| `lib/core/network/dio_client.dart` | Cliente HTTP |
| `lib/core/network/interceptors/*.dart` (3) | Interceptores |
| `lib/core/router/app_router.dart` | Routing (tiene cambios míos ya commiteados + extras de Codex) |
| `lib/core/router/app_routes.dart` | Definiciones de ruta |
| `lib/core/theme/app_constants.dart` | Constantes de tema |
| `lib/core/theme/app_shadows.dart` | Sombras |
| `lib/core/theme/app_typography.dart` | Tipografía |

### Authentication (6 archivos)
| Archivo | Cambio |
|---------|--------|
| `auth_repository_impl.dart` | Auth mock |
| `notification.dart`, `role.dart`, `subscription.dart`, `user.dart` | Entidades de auth |
| `login_use_case.dart` | Use case login |
| `login_page.dart` | Página login |

### Clubs (12 archivos)
| Archivo | Cambio |
|---------|--------|
| `category.dart` | Entidad |
| `team.dart` | Entidad |
| `category_detail_page.dart` | UI |
| `category_form_page.dart` | UI |
| `club_detail_page.dart`, `club_form_page.dart`, `clubes_page.dart` | UI |
| `team_detail_page.dart` | UI (tiene cambios míos ya commiteados + extras de Codex) |
| `team_form_page.dart` | UI |
| `club_providers.dart` | Providers |
| `category_form.dart`, `club_form.dart`, `team_form.dart` | Form widgets |

### Equipos / Home / Live (4 archivos)
| Archivo | Cambio |
|---------|--------|
| `equipos_page.dart` | UI |
| `home_page.dart` | UI (dead code) |
| `inicio_page.dart` | Dashboard |
| `en_vivo_page.dart` | Placeholder |

### Matches (7 archivos)
| Archivo | Cambio |
|---------|--------|
| `event.dart`, `match.dart`, `player.dart`, `referee.dart`, `statistic.dart`, `venue.dart` | Entidades |
| `partidos_page.dart` | UI |

### Players (10 archivos)
| Archivo | Cambio |
|---------|--------|
| `person.dart`, `player.dart`, `player_position.dart` | Entidades |
| `player_detail_page.dart`, `player_form_page.dart`, `players_page.dart` | UI |
| `person_providers.dart`, `player_providers.dart` | Providers |
| `player_form.dart` | Form widget |

### Profile / Settings / Splash / Streaming (4 archivos)
Pages placeholder con cambios de Codex.

### Tournaments (17 archivos)
| Archivo | Cambio |
|---------|--------|
| `roster_membership_memory_data_source.dart` | Datasource |
| `roster_memory_data_source.dart` | Datasource |
| `roster_membership_repository_impl.dart` | Repository |
| `roster_repository_impl.dart` | Repository |
| `competition.dart` | Entidad |
| `roster.dart`, `roster_membership.dart`, `season.dart` | Entidades |
| `tournament.dart` | Entidad |
| `roster_rules.dart` | Service |
| `roster_detail_page.dart`, `roster_form_page.dart`, `roster_list_page.dart` | Pages |
| `season_detail_page.dart`, `season_form_page.dart`, `season_list_page.dart` | Pages |
| `tournament_providers.dart` | Providers |
| `roster_form.dart`, `roster_member_form.dart`, `season_form.dart` | Form widgets |

### Shared Widgets (10 archivos)
| Archivo | Cambio |
|---------|--------|
| `sb_avatar.dart`, `sb_button.dart`, `sb_confirm_dialog.dart` | Shared |
| `sb_divider.dart`, `sb_form_section.dart`, `sb_input.dart` | Shared |
| `sb_loading.dart`, `sb_logo.dart`, `sb_scaffold.dart` | Shared |
| `app_shell.dart` | Navigation shell |

### Tests (1 archivo)
| Archivo | Cambio |
|---------|--------|
| `roster_rules_test.dart` | 9 tests (cambiado shirtNumber 7→99) |

### Documentación (1 archivo)
| Archivo | Cambio |
|---------|--------|
| `CURRENT_PROJECT_STATE.md` | Actualizado a v1.2 |

---

## 4. Funcionalidades Terminadas

| Funcionalidad | Sprint | Estado |
|--------------|--------|--------|
| Splash + Login mock | SB-001 | ✅ |
| Home/Dashboard | SB-001 | ✅ |
| Clubs CRUD | SB-002 | ✅ |
| Categories CRUD (post-team) | SB-004.5 | ✅ |
| Teams CRUD | SB-003 | ✅ |
| Players CRUD (Person+Player) | SB-005 | ✅ |
| **Seasons CRUD** | **SB-014** | **✅** |
| **Rosters CRUD** | **SB-014** | **✅** |
| **RosterMemberships CRUD** | **SB-014** | **✅** |
| **Navigation: Temporadas y Planteles** | **SB-014** | **✅** |
| **TeamDetailPage con sección Planteles** | **SB-014** | **✅** |
| **Reglas de negocio (fechas, duplicados, estados bloqueantes)** | **SB-014** | **✅** |
| **Soft delete de membresías** | **SB-014** | **✅** |
| **9 tests unitarios de reglas** | **SB-014** | **✅** |

---

## 5. Funcionalidades Parciales

| Funcionalidad | Problema |
|--------------|----------|
| **Authentication** | LoginPage con botón mock, sin campos reales, sin guard de rutas, sin token persistente |
| **Matches** | Solo lectura (PartidosPage), CRUD no implementado |
| **Live/Streaming** | Placeholder "Próximamente" |
| **Profile/Settings** | Placeholder "Próximamente" |
| **Local Database** | Todo en memoria (Drift pendiente) |
| **`home_page.dart`** | Existe pero no se usa en rutas (dead code) |

---

## 6. Funcionalidades Rotas

| Funcionalidad | Síntoma | Causa |
|--------------|---------|-------|
| **Ninguna detectada** | `flutter analyze` 0 errors, 0 warnings | — |
| **Ninguna detectada** | `flutter test` 9/9 pasando | — |

---

## 7. Tests Existentes

| Archivo | Tests | Estado |
|---------|-------|--------|
| `test/features/tournaments/domain/roster_rules_test.dart` | 9 tests | ✅ All passed |

### Cobertura de tests
1. ✅ Season: rechaza fecha inicio >= fecha fin
2. ✅ RosterMembership: rechaza jugador duplicado
3. ✅ RosterMembership: rechaza dorsal duplicado
4. ✅ RosterMembership: baja lógica conserva registro
5. ✅ RosterMembership: rechaza baja anterior al alta
6. ✅ RosterMembership: rechaza altas en temporada completada
7. ✅ Roster: bloquea modificaciones si está cerrado
8. ✅ Roster: selecciona roster activo
9. ✅ Roster: rechaza múltiples activos

**No hay tests para:** Clubs, Categories, Teams, Players, Matches, providers, datasources, UI.

---

## 8. Tests Fallidos

**0 tests fallidos.** Todos los 9 tests pasan.

---

## 9. Causa Probable del Fallo Original de roster_rules_test.dart

Durante la intervención, el test #4 ("baja lógica conserva el registro") fallaba con:

```
Bad state: El dorsal ya está asignado en este plantel.
  RosterMembershipMemoryDataSource._validateUniqueness
```

**Causa raíz:** La función helper `_membership()` del test tiene `shirtNumber: 7` como valor por defecto. El mock data (`mockRosterMemberships`) ya contiene un registro (`rm-1`) con `rosterId: 'roster-1'` y `shirtNumber: 7`. Al crear un nuevo membership en el test (que usa los mismos defaults: `rosterId: 'roster-1'`, `shirtNumber: 7`), la validación de unicidad del datasource lo rechazaba como dorsal duplicado.

**Solución aplicada:** Se cambió `shirtNumber: 99` en la invocación del test (línea 68 del test). Esto no afecta la validez del test porque el shirt number no es relevante para probar la baja lógica.

**Riesgo residual:** Si se agregan más tests que usen `_membership()` sin sobrescribir `shirtNumber`, colisionarán con `rm-1` (dorsal 7 en roster-1). Se recomienda que los tests usen siempre valores explícitos.

---

## 10. Dependencias y Arquitectura

```
pubspec.yaml                          # Flutter 3.x, Dart 3.7+
├── flutter_riverpod ^2.6.1           # Estado
├── go_router ^16.0.0                 # Routing
├── google_fonts ^6.3.0              # Fuente Inter
├── intl ^0.20.2                     # Internacionalización
├── equatable ^2.0.7                 # Entidades
├── dio ^5.9.0                       # HTTP (sin uso real aún)
├── shared_preferences ^2.5.3        # Persistencia (sin uso real)
├── logger ^2.6.1                    # Logging
├── flutter_svg ^2.2.0               # SVGs (sin uso real)
├── cupertino_icons ^1.0.8           # Iconos (sin uso real)
└── flutter_lints ^6.0.0             # Linting
```

### Arquitectura por capas por feature
```
tournaments/
├── domain/           # Dart puro — entities, enums, repositories (abstract), services
│   ├── entities/     # Season, Roster, RosterMembership, Competition, Tournament
│   ├── enums/        # SeasonStatus, RosterStatus, RosterMembershipStatus, RosterRole
│   ├── repositories/ # SeasonRepository, RosterRepository, RosterMembershipRepository
│   └── services/     # RosterRules (validaciones estáticas)
├── data/             # Implementaciones con memoria
│   ├── datasources/  # SeasonMemoryDataSource, RosterMemoryDataSource, RosterMembershipMemoryDataSource
│   ├── mock/         # mock_seasons (2), mock_rosters (5), mock_roster_memberships (9)
│   └── repositories/ # SeasonRepositoryImpl, RosterRepositoryImpl, RosterMembershipRepositoryImpl
└── presentation/     # Flutter + Riverpod
    ├── providers/    # tournament_providers.dart (6 providers base + 7 derivados)
    ├── pages/        # 5 pages (listado, formularios, detalle)
    └── widgets/      # 3 form widgets
```

### Dependencias entre features
```
tournaments →
  ├── players (player.dart, player_providers.dart)
  └── clubs (team_detail_page.dart usa tournament_providers.dart)
```

---

## 11. Deuda Técnica

| # | Deuda | Tipo | Impacto | Sprint sugerido |
|---|-------|------|---------|-----------------|
| 1 | **89 archivos sin commit** (Codex + cambios no commiteados) | Proceso | Alto: riesgo de perder cambios | Inmediato |
| 2 | **Sin Drift**: todos los datos en memoria | Arquitectura | Alto: datos volátiles | SB-007 |
| 3 | **Sin tests** fuera de tournaments (0% cobertura general) | Calidad | Medio: riesgo de regresiones | Continuo |
| 4 | `Match` colisiona con `dart:core` `Match` | Diseño | Medio: requiere `import as` o rename | Futuro |
| 5 | `AuthUser` no extiende `Equatable` | Consistencia | Bajo | Futuro |
| 6 | `Notification` choca con `dart:core` | Diseño | Medio | Futuro |
| 7 | `home_page.dart` no se usa en rutas (dead code) | Mantenimiento | Bajo | SB-007 |
| 8 | Dependencias muertas (cupertino_icons, flutter_svg, shared_preferences, intl sin uso real) | Mantenimiento | Bajo | SB-007 |
| 9 | `Player.teamId` es TRANSITIONAL (campo duplicado con RosterMembership) | Diseño | Medio: puede confundir hasta eliminación | SB-015 |
| 10 | `withOpacity` deprecated (2 lugares en tournaments) | Estilo | Bajo | Inmediato |
| 11 | `value` deprecated en DropdownButtonFormField (5 lugares en tournaments) | Estilo | Bajo | Inmediato |
| 12 | 45 infos de estilo pre-existentes | Estilo | Bajo | Continuo |

---

## 12. Riesgos

| # | Riesgo | Prob | Impacto | Mitigación |
|---|--------|------|---------|------------|
| R1 | **89 archivos sin commit** pueden perderse | Alta | Alto | Hacer commit y push ahora |
| R2 | Branch `feature/sb-006-seasons-rosters` no está en remoto | Alta | Alto | Hacer push de la rama |
| R3 | Sin persistencia (datos en memoria) | Alta | Medio | Drift en SB-007 |
| R4 | Sin auth, features expuestas | Alta | Alto | SB-008 |
| R5 | `Player.teamId` puede ser usado en lugar de RosterMembership | Media | Medio | Documentado como TRANSITIONAL; educar al equipo |
| R6 | `RosterMembershipMemoryDataSource._validateUniqueness` compara dorsal contra TODOS los memberships del mismo roster, incluyendo históricos inactivos | Baja | Bajo | Podría impedir reasignar un dorsal históricamente usado |

---

## 13. Recomendación para Finalizar SB-014

### Prioridad 1 — Salvar el trabajo actual
```bash
# Commitar todo el trabajo pendiente en la branch
git add -A
git commit -m "chore: commit pre-sprint all uncommitted Codex + manual changes"
git push -u origin feature/sb-006-seasons-rosters
```

### Prioridad 2 — Decidir nombre del sprint
Actualmente hay dualidad **SB-006** / **SB-014** para el mismo trabajo. Recomiendo:
- Estandarizar a **SB-014** (el número que aparece en CURRENT_PROJECT_STATE.md original y en el recovery report)
- Eliminar `docs/SB-006_REPORT.md` (redundante con SB-014_REPORT.md)
- Actualizar `CURRENT_PROJECT_STATE.md` para usar SB-014 consistentemente

### Prioridad 3 — Merge a main (si procede)
```bash
git checkout main
git merge feature/sb-006-seasons-rosters
git push origin main
```

### Prioridad 4 — Siguiente sprint
| Opción | Sprint | Argumento |
|--------|--------|-----------|
| **Recomendada** | **SB-007 (Drift)** | Entidades estables; persistencia es la mayor debilidad actual |
| Alternativa | SB-013 (Matches CRUD) | Si se prefiere funcionalidad de negocio |
| Alternativa | SB-008 (Auth) | Si se necesita proteger rutas |

---

## 14. Lista Exacta de Archivos que Deberían Modificarse

### Para estandarizar SB-006 → SB-014 (3 archivos)
| Archivo | Cambio |
|---------|--------|
| `CURRENT_PROJECT_STATE.md` | Reemplazar "SB-006" por "SB-014" en título, resumen y sección 13 |
| `docs/SB-006_REPORT.md` | Eliminar (redundante) |
| `lib/core/config/app_config.dart` | Verificar si `appName` o constantes usan "SB-006" |

### Si se decide finalizar SB-014 (commit + push)
| Archivo | Acción |
|---------|--------|
| Todos los 89 M + 2 ?? | `git add -A && git commit` |
| `CURRENT_PROJECT_STATE.md` | Actualizar a v2.0 con diagnóstico real |
| `docs/SB-014_REPORT.md` | Ya existe, verificar contenido |
| `docs/SB-006_REPORT.md` | Eliminar si se estandariza a SB-014 |

### Para mejorar calidad (opcional, pre-commit)
| Archivo | Cambio |
|---------|--------|
| `season_list_page.dart:93` | `withOpacity(0.15)` → `withValues(alpha: 0.15)` |
| `season_detail_page.dart:71` | `withOpacity(0.15)` → `withValues(alpha: 0.15)` |
| `roster_form.dart:88,108` | `value: _status` → `initialValue: _status` |
| `roster_member_form.dart:104,128` | `value: _playerId` → `initialValue: _playerId` |
| `season_form.dart:139` | `value: _status` → `initialValue: _status` |

---

## 15. Resumen de Comandos Ejecutados

| Comando | Resultado |
|---------|-----------|
| `flutter pub get` | ✅ 17 paquetes, 0 errores |
| `dart format --output=none --set-exit-if-changed .` | ✅ Sin cambios (formato correcto) |
| `flutter analyze` | ✅ **0 errors, 0 warnings** (45 infos) |
| `flutter test --reporter expanded` | ✅ **9/9 All tests passed** |

---

*Fin del diagnóstico. Esperando autorización para proceder con correcciones.*
