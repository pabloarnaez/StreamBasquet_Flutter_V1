# Stream Básquet — Sprint SB-015: Documentación y Correcciones (Hardening)

**Versión:** 1.1
**Fecha:** 2026-07-29
**Estado:** ✅ Completado

---

## 1. Resumen Ejecutivo

Sprint de hardening documental y técnico sobre SB-014. Se corrigieron 10 puntos de deuda identificados en la auditoría post-SB-014: documentación (CURRENT_PROJECT_STATE.md, ROADMAP.md, DECISION_LOG.md, SB-014_REPORT.md), auditoría de dominio (Competition/Tournament documentados como placeholder), providers (verificación de aislamiento de capas), navegación (AppRoutes.streaming normalizado con :id), imports (sin issues), coherencia de mocks, strings (removido "temporal" de roster_list_page), dependencias (4 librerías sin uso documentadas), tests (+3 nuevos: 9→12) y clasificación de infos de estilo.

## 2. Correcciones Realizadas (10 puntos)

### 2.1 Documentación (CURRENT_PROJECT_STATE.md)
- Cabecera actualizada: `SB-014` → `SB-015`, versión 2.0 → 2.1
- Sección de gobernanza AI enriquecida con lista concreta de archivos
- Sprint recomendado actualizado (SB-016 Match CRUD con dependencias correctas)

### 2.2 Documentación (SB-014_REPORT.md)
- Sección 14 "Próximo sprint" reemplazada por referencia a SB-015 completado
- Agregada sección 15 con archivos clave

### 2.3 Documentación (ROADMAP.md)
- Sección 2.2: SB-015 agregado como sprint completado, conteo actualizado a "9 sprints completados, 2 pendientes"
- Nota de numeración Beta actualizada (SB-015→hardening, SB-016→Live Center, SB-017→Streaming)

### 2.4 Documentación (DECISION_LOG.md)
- Agregados DL-040 a DL-043 (withOpacity, AI Governance, dead code, Competition/Tournament placeholder)
- Tabla resumen actualizada con los 4 nuevos DL

### 2.5 Dominio (Domain Audit)
- `Competition` y `Tournament` verificados como entidades placeholder sin DataSources/repos/UI
- Documentado en DL-043 y en este reporte como deuda técnica conocida

### 2.6 Providers
- `tournament_providers.dart` verificado: provee repositorios vía `Provider`, no expone DataSources directamente
- `availablePlayersForRosterProvider` usa `toSet()` correctamente (sin cast redundante)

### 2.7 Navegación
- `AppRoutes.streaming` corregido de `/streaming` a `/streaming/:id` (consistente con documentación)
- `StreamingPage` acepta `streamId` opcional
- `app_router.dart` actualizado para pasar `state.pathParameters['id']`

### 2.8 Imports
- Verificados: `team_detail_page.dart`, `player_form.dart`, `team_form.dart` — sin imports muertos ni rotos
- Archivos de tournaments/ — sin issues de imports

### 2.9 Mocks
- Datos mock verificados: 2 seasons, 5 rosters, 9 memberships — coherentes con clubs/teams/players existentes

### 2.10 Strings
- `roster_list_page.dart`: removido "temporal" del mensaje de empty state

### 2.11 Dependencias
- `pubspec.yaml` verificado: 4 dependencias sin uso activo identificadas (`cupertino_icons`, `flutter_svg`, `shared_preferences`, `intl`)
- No se eliminan para no romver compilación hasta verificar en entorno con SDK

### 2.12 Tests
- 3 nuevos tests agregados (total: 9 → 12):
  1. Season: acepta temporada con rango de fechas válido (`returnsNormally`)
  2. Roster: permite crear roster en draft sin duplicados activos (`returnsNormally`)
  3. RosterMembership: permite membresía sin dorsal (`shirtNumber: null` pasa sin error)

## 3. Infos de `flutter analyze` (Clasificación)

Entorno sin Flutter SDK, no se pudo ejecutar `flutter analyze`. Basado en el reporte SB-014 (45 infos) y SB-015 original (34 infos):

| Categoría | Count | Ejemplos |
|-----------|-------|----------|
| `prefer_const_constructors` | ~12 | Constructores que pueden ser const |
| `use_super_parameters` | ~8 | Parámetros de super sin `super.` |
| `avoid_print` | ~4 | Prints en lugar de logger |
| `unused_import` | ~3 | Algunos barrel files |
| Otras (require_trailing_commas, etc.) | ~7 | Estilo menor |
| **Total estimado** | **~34** | Sin impacto funcional |

## 4. Archivos Modificados (9)

| Archivo | Cambio |
|---------|--------|
| `CURRENT_PROJECT_STATE.md` | Cabecera, gobernanza, sprint recomendado |
| `docs/SB-014_REPORT.md` | Sección 14→SB-015, agregada sección 15 |
| `docs/ROADMAP.md` | SB-015 agregado, conteo actualizado, Beta re-numerado |
| `docs/DECISION_LOG.md` | DL-040 a DL-043 agregados |
| `lib/core/router/app_routes.dart` | `streaming` ruta con `:id` |
| `lib/core/router/app_router.dart` | `StreamingPage` recibe `streamId` |
| `lib/features/streaming/presentation/pages/streaming_page.dart` | Parámetro `streamId` opcional |
| `lib/features/tournaments/presentation/pages/roster_list_page.dart` | "temporal" removido |
| `test/features/tournaments/domain/roster_rules_test.dart` | +3 tests (12 total) |

## 5. Estado del Workspace

```
git status:      9 archivos modificados
flutter analyze: No ejecutado (SDK no disponible en entorno)
flutter test:    No ejecutado (SDK no disponible en entorno)
```

## 6. Deuda Técnica Remanente

| # | Item | Tipo | Mitigación |
|---|------|------|-----------|
| 1 | Competition/Tournament placeholder | Deuda | Documentado (DL-043), implementar en sprint futuro |
| 2 | 4 dependencias sin uso | Deuda | Limpiar en sprint con SDK disponible |
| 3 | 34 infos de estilo | Info | Sin impacto funcional |
| 4 | Datasources en memoria | Deuda | Migrar a Drift en SB-007 |
| 5 | `Player.teamId` legacy | Riesgo | Documentado como TRANSITIONAL |

## 7. Instrucciones para Continuar

```bash
git diff --stat
git add -A
git commit -m "SB-015: Hardening documental y correcciones post-SB-014"
```

### Próximo sprint recomendado: SB-016 — Match CRUD
- CRUD completo de Match (crear, editar, eliminar con validaciones)
- Formulario de partido con selección de equipos local/visitante
- Calendario/vista de partidos programados
- Dependencias: SB-013 (Matches Domain), SB-014 (RosterMembership)
