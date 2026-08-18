# SB-025 — Web Beta Readiness

**Fecha:** 2026-08-08
**Dependencia:** SB-024 (dashboard) **completado e integrado** en `develop/mvp-v0.2`
(merge `6279c72`, auditado GO).

## Objetivo

Entregar una beta web desplegable con backend real, Auth real, persistencia real
y flujo piloto end-to-end.

## Alcance SB-025

- Plataforma web (`flutter build web` reproducible).
- Configuración por entorno (dev/stg/prod) y variables de entorno.
- Backend real (Supabase aprobado) — agregar SDK solo en este sprint.
- Auth real conectado a repositories prioritarios.
- Persistencia real priorizada:
  1. organizations → 2. memberships/users → 3. clubs → 4. teams → 5. players →
  6. seasons/rosters → 7. matches → 8. convocations → 9. control table → 10. live events.
- Migraciones SQL (V3–V6 de SB-023 y nuevas), RLS validada server-side.
- Datos demo, onboarding mínimo, manejo de errores, observabilidad mínima.
- CI/CD y deploy.
- QA end-to-end.

## Flujo E2E obligatorio del MVP

```
Login → organización → dashboard → club/equipo → jugadores → partido →
convocatoria → Mesa de Control → publicación live → finalizar → logout →
login → recuperar toda la información
```

## Pendientes de SB-023 que SB-025 debe cerrar

- Validar migraciones V3–V6 en Supabase remoto.
- Migrar settings key/value a una fila por tenant.
- Pruebas RLS server-side.
- Terminar y validar el refactor de `tenant_context_service` iniciado fuera de
  SB-024 (test en rojo).

## Criterio de listo (MVP)

- Build web funciona; backend real conectado; Auth real funciona; RLS validada;
  persistencia real verificada; flujo E2E completo; 0 errores / 0 warnings /
  0 skipped; deploy reproducible; usuario piloto puede operar sin intervención técnica.

## No bloquean el MVP

- Infos legacy, golden tests, analytics, UI polishing no crítico, features
  post-MVP, app Android/iOS, streaming de video, estadísticas avanzadas.