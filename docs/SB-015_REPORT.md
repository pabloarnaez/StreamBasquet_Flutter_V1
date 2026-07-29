# SB-015: Correcciones y Documentación Post-SB-014

**Fecha:** 2026-07-28  
**Duración:** 1 sesión  
**Estado:** ✅ Completado

---

## Objetivo

Sprint de consolidación posterior a SB-014 (Seasons & Rosters) para corregir deuda técnica, actualizar documentación estratégica y preparar la base documental para SB-016 (Match CRUD).

---

## Entregables

### Correcciones

| # | Archivo | Cambio | Motivo |
|---|---------|--------|--------|
| 1 | `lib/features/tournaments/presentation/pages/season_list_page.dart` | `withOpacity` → `.withValues(alpha:)` | Deprecado en Flutter 3.33+ |
| 2 | `lib/features/tournaments/presentation/pages/season_detail_page.dart` | `withOpacity` → `.withValues(alpha:)` | Deprecado en Flutter 3.33+ |
| 3 | `lib/features/home/presentation/pages/home_page.dart` | Archivo eliminado | Dead code: sin imports activos en ninguna ruta |

### Documentación

| Documento | Cambios |
|-----------|---------|
| **CURRENT_PROJECT_STATE.md** | v2.0 → sección SB-015 agregada, issues actualizados, SB-016 recomendado |
| **ROADMAP.md** | SB-014 agregado como sprint Alpha completado; Beta sprints re-numerados (SB-014→SB-015, SB-015→SB-016, SB-016→SB-017, etc.) |
| **DECISION_LOG.md** | 3 ADRs: DL-037 (trazabilidad numeración), DL-038 (RosterRules domain service), DL-039 (Season autónoma) |
| **DOMAIN_MODEL.md** | Season marcado como ✅ Implementado en SB-014; tabla §12.3 actualizada; estrategia SB-014 agregada |
| **MVP_SUCCESS_CRITERIA.md** | MVP-06 (Roster) ✅ SB-014; MVP-09 (Competencia/Temporada) ⚡ parcial; progreso actualizado a 5/17 + 1 parcial |
| **docs/SB-015_REPORT.md** | Este documento |

### Formateo

- `dart format .` — 16 archivos formateados

---

## Verificación

| Herramienta | Resultado |
|-------------|-----------|
| `flutter analyze` | 0 errors, 0 warnings (34 infos pre-existentes) |
| `flutter test` | 9/9 tests pasando |

---

## Notas Técnicas

1. **`value` → `initialValue` en DropdownButtonFormField:** Se detectaron 6 ocurrencias deprecated en los formularios de SB-014 (roster_form, roster_member_form, season_form). Se decidió NO corregirlas porque `initialValue` cambia la semántica (valor inicial vs. valor controlado) y requiere verificación de comportamiento. Quedan como 6 infos adicionales.

2. **Colisión de numeración SB-014:** El roadmap original planificaba SB-014 como "Live Center" en Beta. El SB-014 real implementó Seasons & Rosters. Se resolvió con DL-037 (trazabilidad) y re-numerando Beta en ROADMAP.md.

3. **Player.teamId transitional:** Se mantiene como campo transicional sin migración forzada. DL-036 documenta la estrategia.

---

## Próximo Sprint: SB-016 — Match CRUD

### Dependencias
- SB-013 (Match domain entity) — ya existe con estructura básica
- SB-014 (RosterMembership) — para alineaciones
- SB-015 (esta base documental)

### Entregables esperados
- CRUD completo de Match (crear, editar, eliminar)
- Formulario de partido con selección de local/visitante
- Calendario de partidos programados
- Navegación jerárquica: /temporadas/:id/partidos
- Tests unitarios para reglas de dominio del partido

---

*Stream Básquet — SB-015 Report — 2026-07-28*
