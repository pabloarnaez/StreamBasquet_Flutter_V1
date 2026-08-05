# SB-023.2A — Tenant Boundary Core

Fecha: 2026-08-05
Rama: `feature/sb-023-multi-tenant`
Base: `733a869` (reauditoría NO-GO)
Alcance: cerrar únicamente los bloqueantes 1 y 2 de la reauditoría.

## Resultado ejecutivo

**Bloqueante 1 (repositories institucionales no tenant-aware): CERRADO.**
**Bloqueante 2 (organizationId nullable, vacío o mutable): CERRADO.**

Los dos bloqueantes técnicos estrictos del alcance quedan resueltos sobre
Memory y Supabase. La integración en `develop/mvp-v0.2` y SB-023.2B no se
realizaron en esta iteración.

## Bloques 3, 4 y 5 (fuera de alcance de 2A)

- Bloqueante 3 (provisioning atómico): no es parte de 2A; sigue abierto.
- Bloqueante 4 (RLS completa): no es parte de 2A; sigue abierto.
- Bloqueante 5 (FKs/índices cross-tenant): no es parte de 2A; sigue abierto.

## Cambios

### Errores tipados (`lib/core/errors/tenant_exception.dart`)

- `InvalidOrganizationId`: `organizationId` vacío/blank.
- `TenantContextRequired`: se requiere contexto de tenant.
- `TenantMismatch`: la entidad no pertenece al tenant solicitado.
- `CrossTenantAccessDenied`: acceso denegado a recurso de otro tenant.
- `ResourceNotFoundInTenant`: recurso inexistente dentro del tenant.
- Helpers `requireOrganizationId` y `organizationIdFromJson`.

### Contratos tenant-aware por feature

Todas las entidades institucionales migraron a `organizationId` no nullable,
validado en runtime, incluido en equality y JSON:

Club, Category, Team, Person, Player, Season, Roster, RosterMembership, Match,
Convocation, ControlTableSession, ControlTableTeam, ControlTablePlayer,
MatchEvent, PublicMatchSnapshot, PublicMatchEvent, LiveMatchFeed,
RemoteSyncSession, PendingSyncOperation, SyncConflict, AuditEntry, Outbox,
OrganizationSettings y Membership.

APIs institucionales eliminadas y reemplazadas:

- `getAll()` → `getAllByOrganization(organizationId)`
- `getById(String id)` → `getById(organizationId, id)`
- `watchAll()` → `watchByOrganization(organizationId)`
- `update(entity)` → `update(organizationId, entity)`
- `delete(String id)` → `delete(organizationId, id)`

No se introdujo `TenantScope` global mutable: el tenant se propaga como
parámetro explícito en datasources, repositories y providers.

### Datasources Memory y Supabase

- Validan `organizationId` no vacío.
- Filtran en datasource/query, no después en repository.
- Rechazan cross-tenant con errores tipados.
- Preservan el tenant en create/update.
- Filtran streams por tenant.
- Sin fallback ni tenant global mutable.

### Providers y callers

- `activeOrganizationId` es obligatorio; los repositorios no se ejecutan sin
  tenant (`TenantContextRequired`/`StateError`).
- Las consultas por match/sesión reciben `(organizationId, matchId)`.
- Los providers derivados invalidan o re-resuelven al cambiar de tenant.

### Mocks

Todos los mocks institucionales declaran `organizationId` explícito (`org-a` /
`org-b`), permitiendo que los tests de aislamiento no dependan de datos globales.

## Tests

Regresión agregada en `test/features/organizations/domain/tenant_boundary_core_test.dart`
y casos adicionales en features:

- `getAllByOrganization` devuelve sólo filas del tenant A.
- `getById('org-a', idB)` falla con `CrossTenantAccessDenied`.
- `update`/`delete` cross-tenant fallan con `TenantMismatch` /
  `CrossTenantAccessDenied`.
- Streams no mezclan tenants.
- Provider sin tenant no ejecuta el repository.
- Cambio A→B descarta datos de A.
- `organizationId` vacío falla con `InvalidOrganizationId`.
- JSON sin tenant falla con `TenantContextRequired`.
- Equality incluye el tenant.
- `copyWith` no permite cambiar el tenant.

Cobertura de entidades: Club, Team, Player, Match, Convocation,
ControlTablePlayer, PublicMatchEvent, RemoteSyncSession, AuditEntry,
OrganizationSettings (en `tenant_boundary_core_test`) más tests existentes de
datasources/repositories de cada feature.

## Búsquedas finales

- `String? organizationId`: sólo en catálogo de autorización (Role), auditoría
  de acceso de autenticación y branding state (no institucional). Documentado
  como global legítimo.
- `organizationId = ''`: 0 coincidencias.
- `getAll()` / `getById(String id)`: sólo en Organization root (el tenant
  mismo) y catálogos Role/Permission. Documentado como global legítimo.
- `watchAll`: 0 coincidencias.

## Quality gate

- `dart format .` / `--set-exit-if-changed .`: limpio.
- `flutter analyze`: 0 errores, 0 warnings.
- `flutter test --reporter expanded`: suite completa en verde, 0 skipped.
- `git diff --check`: limpio.

## Pendientes

- SB-023.2B (provisioning atómico / bloqueante 3).
- SB-023.2C (RLS completa y FKs/índices cross-tenant / bloqueantes 4 y 5).
- Validación remota de la migración en Supabase.
