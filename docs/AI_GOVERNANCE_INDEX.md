# AI Governance Index

Este índice describe cada archivo de gobernanza y qué agente debe leerlo.

## Archivos en raíz

| Archivo | Obligatorio para | Propósito |
|---------|------------------|-----------|
| `AGENTS.md` | Todos los agentes | Reglas obligatorias de comportamiento, flujo de trabajo y calidad mínima |
| `AI_MEMORY.md` | Agentes nuevos o sin historial | Memoria persistente del proyecto: decisiones, estado, pendientes |
| `ARCHITECTURE_RULES.md` | Agentes que modifican código | Stack técnico, capas, bounded contexts, reglas arquitectónicas |
| `CODE_STYLE.md` | Agentes que escriben código | Estilo Dart/Flutter, convenciones, imports, comentarios |
| `DEFINITION_OF_DONE.md` | Agentes que cierran sprints | Criterios de producto, código, tests, UX, documentación, Git |
| `DEVELOPMENT_WORKFLOW.md` | Agentes que implementan sprints | Flujo preparación → implementación → validación → documentación → cierre |
| `DOCUMENTATION_RULES.md` | Agentes que actualizan docs | Archivos obligatorios, formato, regla de veracidad |
| `GIT_WORKFLOW.md` | Agentes que hacen commits | Política de ramas, commits convencionales, cierre de sprint |
| `PRODUCT_CONTEXT.md` | Agentes nuevos | Visión del producto, problema, MVP, usuarios |
| `PROJECT_GOVERNANCE.md` | Agentes con dudas de autoridad | Roles, jerarquía de decisiones, gestión de conflictos y alcance |
| `SPRINT_TEMPLATE.md` | Agentes que abren nuevos sprints | Plantilla para definir objetivo, alcance, criterios, entregables |

## Orden de lectura recomendado

1. `PRODUCT_CONTEXT.md` — entender el producto
2. `AGENTS.md` — entender el rol y las reglas
3. `PROJECT_GOVERNANCE.md` — entender la autoridad
4. `DEVELOPMENT_WORKFLOW.md` — entender el flujo
5. `DEFINITION_OF_DONE.md` — entender cuándo terminar
6. `ARCHITECTURE_RULES.md` — entender la arquitectura
7. `CODE_STYLE.md` — entender el estilo
8. `DOCUMENTATION_RULES.md` — entender la documentación
9. `GIT_WORKFLOW.md` — entender Git
10. `AI_MEMORY.md` — cargar contexto persistente
11. `SPRINT_TEMPLATE.md` — (si abre sprint nuevo)

## Archivos de proyecto complementarios

| Archivo | Propósito |
|---------|-----------|
| `CURRENT_PROJECT_STATE.md` | Estado actual completo del proyecto |
| `docs/ROADMAP.md` | Roadmap de fases y sprints |
| `docs/DECISION_LOG.md` | Registro de decisiones (ADRs) |
| `docs/DOMAIN_MODEL.md` | Modelo de dominio completo |
| `docs/MVP_SUCCESS_CRITERIA.md` | Criterios de éxito del MVP |
| `docs/SB-XXX_REPORT.md` | Reportes de sprint |

---

*Stream Básquet — AI Governance Index — 2026-07-28*
