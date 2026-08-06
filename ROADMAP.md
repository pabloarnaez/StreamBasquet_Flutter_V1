# Roadmap — Stream Básquet MVP v1.0

## MVP v1.0 Master Plan

### SB-023.1 Multi-tenant hardening

ImplementaciÃ³n local completa y en quality gate para re-auditorÃ­a. SB-024 no comenzÃ³. Antes de producciÃ³n resta desplegar y validar RLS/FKs en Supabase remoto.

Referencia oficial: `docs/MASTER_PLAN_V1.md`

Completado e integrado en `develop/mvp-v0.2`:

| Sprint | Nombre | Estado |
|--------|--------|--------|
| SB-017 | Convocations | ✅ |
| DS-001 | Design System Foundations | ✅ |
| SB-018 | Control Table | ✅ |
| SB-019 | Live Match Events | ✅ |
| SB-020 | Remote Sync | ✅ |
| SB-021 | Persistence Backend | ✅ |

Roadmap restante:

| Sprint | Nombre | Prioridad | Dependencias | Duración est. |
|--------|--------|-----------|-------------|---------------|
| SB-022 | Authentication and Authorization | 🔴 Alta | SB-021 | 3–5 días |
| SB-023 | Multi-tenant Organizations | 🔴 Alta | SB-022 | 3–5 días |
| SB-024 | Institutional Dashboard | 🟡 Media | SB-023 | 3–5 días |
| SB-025 | Web Platform and Closed Beta | 🔴 Alta | SB-024 | 5–8 días |

Estimación MVP piloto: **25–35 días efectivos** desde SB-020.

Para el detalle completo de visión, alcance, arquitectura, modelo de datos, seguridad, offline, UX, métricas y definición de MVP terminado, consultar el documento oficial `docs/MASTER_PLAN_V1.md`.
# Estado SB-023

Multi-tenant Organizations implementado en aplicación y preparado en SQL. Siguiente: SB-024 Dashboard, condicionado a validar RLS remotamente.
