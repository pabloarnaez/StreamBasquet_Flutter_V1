# AI Governance Index

## Objetivo de cada archivo

| Archivo | Ubicación | Obligatorio para | Propósito |
|---------|-----------|------------------|-----------|
| **AGENTS.md** | Raíz | Todos los agentes | Reglas de comportamiento, flujo obligatorio, prohibiciones, calidad mínima |
| **PRODUCT_CONTEXT.md** | Raíz | Agentes nuevos | Visión del producto, problema, propuesta de valor, MVP, usuarios |
| **CURRENT_PROJECT_STATE.md** | Raíz | Todos los agentes | Estado actual del proyecto: features, arquitectura, pendientes, riesgos |
| **AI_MEMORY.md** | Raíz | Agentes nuevos o sin historial | Memoria persistente: decisiones consolidadas, estado, reglas para futuros agentes |
| **PROJECT_GOVERNANCE.md** | Raíz | Agentes con dudas de autoridad | Roles, jerarquía de decisiones, gestión de conflictos y alcance |
| **DEVELOPMENT_WORKFLOW.md** | Raíz | Agentes que implementan sprints | Flujo preparación → implementación → validación → documentación → cierre |
| **ARCHITECTURE_RULES.md** | Raíz | Agentes que modifican código | Stack, capas, bounded contexts, reglas arquitectónicas vigentes |
| **CODE_STYLE.md** | Raíz | Agentes que escriben código | Estilo Dart/Flutter, convenciones, imports, comentarios |
| **DOCUMENTATION_RULES.md** | Raíz | Agentes que actualizan documentación | Archivos obligatorios, formato, regla de veracidad |
| **GIT_WORKFLOW.md** | Raíz | Agentes que hacen commits | Política de ramas, commits convencionales, cierre de sprint |
| **DEFINITION_OF_DONE.md** | Raíz | Agentes que cierran sprints | Criterios verificables de producto, código, tests, UX, documentación, Git |
| **SPRINT_TEMPLATE.md** | Raíz | Agentes que abren sprints nuevos | Plantilla con objetivo, alcance, criterios, entregables |

## Orden obligatorio de lectura

> **Regla:** Todo agente debe leer los archivos en este orden antes de modificar cualquier archivo del repositorio.

| Paso | Archivo | Tiempo estimado |
|------|---------|-----------------|
| 1 | `AGENTS.md` | 2 min |
| 2 | `PRODUCT_CONTEXT.md` | 3 min |
| 3 | `CURRENT_PROJECT_STATE.md` | 5 min |
| 4 | `AI_MEMORY.md` | 3 min |
| 5 | `PROJECT_GOVERNANCE.md` | 2 min |
| 6 | `DEVELOPMENT_WORKFLOW.md` | 3 min |
| 7 | `ARCHITECTURE_RULES.md` | 3 min |
| 8 | `CODE_STYLE.md` | 2 min |
| 9 | `DOCUMENTATION_RULES.md` | 2 min |
| 10 | `GIT_WORKFLOW.md` | 2 min |
| 11 | `DEFINITION_OF_DONE.md` | 2 min |
| 12 | Documentación específica del sprint | Variable |

## Relación entre capas

```
GOBERNANZA (cómo trabajar)
  AGENTS.md → PROJECT_GOVERNANCE.md → DEVELOPMENT_WORKFLOW.md
       ↓
ARQUITECTURA (cómo construir)
  ARCHITECTURE_RULES.md → CODE_STYLE.md → DOCUMENTATION_RULES.md
       ↓
PRODUCTO (qué construir)
  PRODUCT_CONTEXT.md → CURRENT_PROJECT_STATE.md → AI_MEMORY.md
       ↓
EJECUCIÓN (cómo cerrar)
  SPRINT_TEMPLATE.md → GIT_WORKFLOW.md → DEFINITION_OF_DONE.md
```

## Reglas para nuevos agentes

1. **Lee siempre el contexto completo antes de modificar.** No asumas conocimiento previo.
2. **No reabras decisiones consolidadas** sin evidencia nueva que lo justifique.
3. **No elimines código legacy sin migración.** Lo legacy se reemplaza, no se borra.
4. **No implementes infraestructura antes del flujo principal.** Primero el MVP, después la persistencia.
5. **No confundas documentación futura con funcionalidad ya implementada.** Verifica siempre con `flutter analyze` y `flutter test`.
6. **No preguntes por cada cambio.** Implementa directamente lo que esté dentro del alcance autorizado.
7. **Detente solo si hay una decisión de producto no resuelta**, riesgo de pérdida de datos, dependencia bloqueante o contradicción documental que no puedas resolver técnicamente.

## Procedimiento para actualizar AI_MEMORY.md

Actualizar `AI_MEMORY.md` al final de cada sprint si:

- Se completó una feature nueva → agregar a "Completado"
- Se identificó un nuevo pendiente para MVP → agregar a "Pendiente para MVP"
- Se tomó una decisión arquitectónica irreversible → agregar a "Decisiones consolidadas"
- Cambió el alcance del MVP → actualizar "Fuera del MVP inicial"
- Cambiaron las reglas para futuros agentes → actualizar "Reglas para futuros agentes"

**No se debe** sobrescribir información histórica ni eliminar decisiones previas.

## Procedimiento para cerrar un sprint

1. Verificar que todo el alcance autorizado está implementado.
2. Ejecutar `dart format .` y `flutter analyze`.
3. Ejecutar `flutter test`.
4. Corregir fallos hasta 0 errors, 0 warnings, todos los tests pasando.
5. Actualizar `CURRENT_PROJECT_STATE.md` con el estado del sprint.
6. Actualizar `docs/DECISION_LOG.md` con nuevas decisiones.
7. Actualizar `docs/DOMAIN_MODEL.md` si cambiaron entidades o relaciones.
8. Actualizar `docs/MVP_SUCCESS_CRITERIA.md` si avanzó el MVP.
9. Actualizar `AI_MEMORY.md` con el nuevo estado.
10. Generar reporte `docs/SB-XXX_REPORT.md`.
11. Hacer commit si el sprint lo autoriza.
12. No hacer push ni merge sin autorización explícita.

## Documentación complementaria del proyecto

| Archivo | Propósito |
|---------|-----------|
| `docs/ROADMAP.md` | Fases, sprints planificados, dependencias entre sprints |
| `docs/DECISION_LOG.md` | Registro de Architecture Decision Records (ADRs) |
| `docs/DOMAIN_MODEL.md` | Modelo de dominio completo: entidades, relaciones, reglas, estado de implementación |
| `docs/MVP_SUCCESS_CRITERIA.md` | Criterios de éxito del MVP: 17 pasos trazables |
| `docs/SB-XXX_REPORT.md` | Reportes individuales de cada sprint completado |
| `docs/AI_GOVERNANCE_INSTALLATION_REPORT.md` | Reporte de instalación del sistema de gobernanza |

---

*Stream Básquet — AI Governance Index — 2026-07-28*
