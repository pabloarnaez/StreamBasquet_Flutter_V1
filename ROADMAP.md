# Roadmap — Stream Básquet MVP v1.0

## MVP v1.0 Master Plan

### SB-023.1 Multi-tenant hardening

ImplementaciÃ³n local completa, auditada (**GO para integración**, `docs/reports/SB-023_FINAL_AUDIT_REPORT.md`) e integrada en `develop/mvp-v0.2`. SB-024 no comenzó. Antes de producción resta desplegar y validar RLS/FKs y la migración de settings key/value en Supabase remoto.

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
| SB-022 | Authentication and Authorization | ✅ |
| SB-023 | Multi-tenant Organizations | ✅ |

Roadmap restante:

| Sprint | Nombre | Prioridad | Dependencias | Duración est. |
|--------|--------|-----------|-------------|---------------|
| SB-024 | Institutional Dashboard | 🟡 Media | SB-023 | 3–5 días |
| SB-025 | Web Platform and Closed Beta | 🔴 Alta | SB-024 | 5–8 días |

Estimación MVP piloto: **25–35 días efectivos** desde SB-020.

Para el detalle completo de visión, alcance, arquitectura, modelo de datos, seguridad, offline, UX, métricas y definición de MVP terminado, consultar el documento oficial `docs/MASTER_PLAN_V1.md`.
# Estado SB-023

Multi-tenant Organizations auditado (GO) e integrado en `develop/mvp-v0.2`. Siguiente: SB-024 Dashboard, condicionado a validar RLS y migrations en Supabase remoto.
