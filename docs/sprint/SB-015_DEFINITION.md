# SB-015: Correcciones, Documentación y Gobernanza IA

**Estado:** Completado

---

## Objetivo

Consolidar SB-014 (Seasons & Rosters): corregir deuda técnica (deprecated APIs, dead code), actualizar documentación estratégica (ROADMAP, DECISION_LOG, DOMAIN_MODEL, MVP_SUCCESS_CRITERIA), e incorporar el sistema de gobernanza para agentes IA.

## Contexto

SB-014 completó las entidades Season, Roster y RosterMembership con CRUD y validaciones. Quedaron pendientes: 2 deprecated `withOpacity` (Flutter 3.33+), un archivo dead code (`home_page.dart`), y documentación estratégica desactualizada. Adicionalmente, el Product Owner entregó el paquete `stream_basquet_ai_governance` para incorporar.

- Sprint anterior: `docs/SB-014_REPORT.md`
- ADRs: DL-036 (RosterMembership source of truth), DL-037 (trazabilidad numeración), DL-038 (RosterRules domain service), DL-039 (Season autónoma)

## Alcance incluido

1. Corregir 2 deprecated `withOpacity` → `.withValues(alpha:)` en season_list_page y season_detail_page
2. Eliminar `home_page.dart` (dead code, sin imports activos en rutas)
3. Ejecutar `dart format .`
4. Actualizar `ROADMAP.md`: agregar SB-014 como sprint Alpha completado, re-numerar Beta (SB-014→SB-015, SB-015→SB-016, SB-016→SB-017, etc.)
5. Actualizar `DECISION_LOG.md`: agregar DL-038 (RosterRules), DL-039 (Season autónoma)
6. Actualizar `DOMAIN_MODEL.md`: marcar Season como ✅ Implementado
7. Actualizar `MVP_SUCCESS_CRITERIA.md`: MVP-06 (Roster) ✅, MVP-09 (Temporada) ⚡
8. Incorporar AI Governance Pack: 12 archivos normativos en raíz + `docs/AI_GOVERNANCE_INDEX.md`
9. Actualizar `README.md` con sección "AI Development Governance"
10. Actualizar `CURRENT_PROJECT_STATE.md` con estado SB-015 + gobernanza
11. Actualizar `AI_MEMORY.md` con estado real del proyecto
12. Mover `OPENCODE_BOOTSTRAP_PROMPT.md` a `docs/prompts/`
13. Generar reportes: `docs/SB-015_REPORT.md`, `docs/AI_GOVERNANCE_SETUP_REPORT.md`, `docs/AI_GOVERNANCE_INSTALLATION_REPORT.md`

## Fuera de alcance

- Streaming (SB-016 renombrado en el roadmap; spec trasladado a `specs/SB-016_STREAMING.md`)
- Match CRUD (próximo sprint SB-016)
- Auth (SB-008, pendiente)
- Local Database / Drift (SB-007, pendiente)
- Corrección de infos de estilo o deprecated `value` → `initialValue` (deuda técnica documentada)

## Reglas de negocio

- Ninguna nueva. Sprint exclusivamente de corrección y documentación.

## Arquitectura

### Capa Domain

- Sin cambios.

### Capa Data

- Sin cambios.

### Capa Presentation

- Archivo eliminado: `lib/features/home/presentation/pages/home_page.dart` (dead code, no referenciado en rutas).

## UX

- Sin cambios en UX.

## Navegación

- Sin cambios.

## Providers

- Sin cambios.

## Tests mínimos

- 9 tests existentes en `test/features/tournaments/domain/roster_rules_test.dart` deben seguir pasando.

## Documentación esperada

| Documento | Estado |
|-----------|--------|
| `docs/SB-015_REPORT.md` | ✅ Generado |
| `docs/AI_GOVERNANCE_INDEX.md` | ✅ Generado |
| `docs/AI_GOVERNANCE_SETUP_REPORT.md` | ✅ Generado |
| `docs/AI_GOVERNANCE_INSTALLATION_REPORT.md` | ✅ Generado |
| `CURRENT_PROJECT_STATE.md` | ✅ Actualizado |
| `docs/DOMAIN_MODEL.md` | ✅ Actualizado |
| `docs/DECISION_LOG.md` | ✅ Actualizado |
| `docs/MVP_SUCCESS_CRITERIA.md` | ✅ Actualizado |
| `docs/ROADMAP.md` | ✅ Actualizado |
| `README.md` | ✅ Actualizado |
| `AI_MEMORY.md` | ✅ Actualizado |
| `SPRINT_TEMPLATE.md` | ✅ Expandido |
| `docs/AI_GOVERNANCE_INDEX.md` | ✅ Creado |
| `specs/SB-016_STREAMING.md` | ✅ Renombrado desde SB-015 |

## Validación

```bash
flutter pub get    # ✅ OK
dart format .      # ✅ 16 archivos formateados
flutter analyze    # ✅ 0 errors, 0 warnings (34 infos)
flutter test       # ✅ 9/9 passed
```

## Criterios de aceptación

- [x] `flutter analyze`: 0 errores y 0 warnings
- [x] `flutter test`: 9/9 aprobados
- [x] Documentación actualizada
- [x] Sin dependencias nuevas
- [x] Sin merge automático
- [x] Sin código muerto introducido
- [x] Sin reglas de negocio en widgets

## Entregables

- Código: 2 deprecated corregidos, 1 dead code eliminado
- Tests: 9/9 pasando
- Documentación: 4 reportes generados, 7 documentos actualizados, 12 archivos de gobernanza incorporados
- `AI_MEMORY.md`: actualizado con estado real
