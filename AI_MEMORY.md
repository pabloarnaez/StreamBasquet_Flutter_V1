# AI_MEMORY.md

## SB-023.1

- Tenant siempre explÃ­cito; ningÃºn repository institucional expone lecturas globales.
- `organizationId` no cambia por `copyWith`; caches y streams usan claves compuestas.
- MÃ³dulo y permiso son condiciones acumulativas.
- Provisioning Memory revierte organization/settings/membership/audit/selecciÃ³n.
- El bloqueo de Dart era el archivo de sesiÃ³n de telemetrÃ­a del sandbox.
- Deuda aceptada: validaciÃ³n server-side remota de RLS/FKs.

## Memoria operativa de Stream Básquet

### Filosofía

- Product first.
- Architecture second.
- Code third.
- Configuration before programming.
- One source of truth.
- MVP before infrastructure definitiva.

### Decisiones consolidadas

- Flutter como cliente principal.
- Clean Architecture + Feature First.
- Riverpod para estado.
- GoRouter para navegación.
- `Person` como base reutilizable.
- `Player` compone a `Person`.
- `RosterMembership` reemplaza conceptualmente la relación permanente Player → Team.
- `Player.teamId` permanece temporalmente por compatibilidad.
- Las bajas de membresía son lógicas.
- Drift se posterga hasta estabilizar el dominio.
- El producto será SaaS multi-tenant.
- Flutter continuará como frontend.
- La infraestructura se mantendrá desacoplada del dominio.
- Supabase es el backend objetivo (PostgreSQL, Auth, RLS) — alternativa recomendada.
- SQL versionado es la fuente de verdad del schema.
- Datasources intercambiables Memory ↔ Supabase según entorno.
- Auditoría centralizada para operaciones críticas.
- Cada tenant debe mantener aislamiento de datos.
- El MVP prioriza web responsive.
- No se implementarán streaming de video ni estadísticas avanzadas antes del MVP.
- El objetivo inmediato es completar SB-022 a SB-025.

### Estado conocido

Completado e integrado en `develop/mvp-v0.2`:

- App Shell, Clubs, Categories, Teams, Person/Players, Season, Roster, RosterMembership.
- SB-014 (Seasons & Rosters).
- SB-015 (Hardening: deprecated fixes, dead code removal, governance pack).
- SB-016 (Match CRUD: entidad Match, MatchStatus enum, MatchRules, 23 tests).
- SB-017 (Convocatorias por partido y plantel).
- DS-001 (Design System Foundations).
- SB-018 (Control Table: sesiones, reloj, eventos, undo, finish inmutable).
- SB-019 (Live Match Events: proyección pública, reconciliación, feed).
- SB-020 (Remote Sync: outbox, cursor, reconciliación, remoto simulado).
- SB-021 (Persistence & Backend): migraciones SQL versionadas, datasources
  Supabase, auditoría centralizada.

Validación actual (develop/mvp-v0.2):

- `flutter analyze`: 0 errors, 0 warnings, 40 infos.
- `flutter test`: 179/179 passed.
- Rama: `develop/mvp-v0.2`. Publicado en origin.

Fuente de verdad de pertenencia:

- `RosterMembership` es la fuente de verdad para jugador ↔ equipo ↔ temporada.
- `Player.teamId` permanece como campo legacy por compatibilidad transitoria.

Fuente de verdad del schema de base de datos:

- `supabase/migrations/20260730000001_initial_schema.sql`

Pendiente para MVP (según Master Plan V1):

- SB-022 Autenticación y Autorización.
- SB-023 Multi-tenant Organizations.
- SB-024 Dashboard Institucional.
- SB-025 Plataforma Web y Beta.

### Fuera del MVP inicial (según Master Plan V1)

- streaming de video;
- overlays avanzados;
- estadísticas individuales completas;
- quintetos y sustituciones automáticas;
- IA, scouting, marketplace;
- hardware dedicado;
- app nativa (iOS/Android nativo);
- pagos automáticos.
- auth completa (SB-008, pendiente);
- permisos completos;
- Drift (SB-007, fuera de alcance);
- sincronización multi-dispositivo;
- elegibilidad avanzada;
- streaming profesional;
- estadísticas avanzadas.

### Estado de la documentación

- DS-001: design system funcional en `lib/core/design_system/`, catálogo
  interno `/internal/design-system` y migración incremental documentada.
- `docs/ROADMAP.md`: actualizado con SB-016 completado y Beta re-numerado.
- `docs/DECISION_LOG.md`: 43 ADRs registrados.
- `docs/DOMAIN_MODEL.md`: Season ✅, Match ✅ implementado.
- `docs/MVP_SUCCESS_CRITERIA.md`: MVP-06 ✅, MVP-09 ⚡.
- `CURRENT_PROJECT_STATE.md`: v3.0 actualizado.
- Gobernanza IA: 12 archivos en raíz + índices en `docs/`.

### Reglas para futuros agentes

- No reabrir decisiones consolidadas sin evidencia.
- No eliminar legacy sin migración.
- No implementar infraestructura antes del flujo principal.
- No confundir documentación futura con funcionalidad ya implementada.
# Memoria SB-018

- Mesa de Control consume únicamente Convocation `locked`.
- Nunca reconstruye participantes desde RosterMembership vivo o Player.teamId.
- ControlTableSession es única por partido y `finished` es inmutable.
- ClockSource permite reloj determinista y tests sin esperas reales.
- Undo registra `eventUndone`; no elimina historial.

# Memoria SB-019

- MatchEvent interno es la fuente autoritativa; eventos públicos son proyecciones.
- sourceSequence preserva trazabilidad; publicSequence es compacta y estable.
- sessionCreated y clockReset se reflejan en snapshot, no en el feed público.
- La pantalla pública solo consume LiveMatchRepository y no expone mutaciones.
- Finished cierra publicaciones posteriores; los gaps requieren rebuild.
# Memoria agregada por SB-020

- Remote Sync consume exclusivamente `LiveMatchRepository`; nunca reconstruye
  el feed desde roster vivo ni modifica la Mesa de Control.
- La identidad remota se deriva de forma determinista y la outbox conserva
  operaciones offline.
- Backend, persistencia durable, auth y seguridad quedan detrás de puertos para
  SB-021.
# Memoria SB-023

- `OrganizationMembership` habilita acceso; nunca confiar en el tenant recibido desde UI.
- El cambio de tenant debe reemplazar contexto, roles, settings y caché como unidad.
- La aplicación Memory funciona; RLS/FKs requieren deploy y pruebas remotas.
- SB-024 es el próximo sprint y debe ser tenant-aware desde cada provider.
