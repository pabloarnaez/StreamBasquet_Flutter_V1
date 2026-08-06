# SB-023.2B — Atomic Organization Provisioning

Fecha: 2026-08-05
Rama: `feature/sb-023-multi-tenant`
Base: `e34d4b8` (SB-023.2A)

## Resultado ejecutivo

`OrganizationProvisioningService` ahora es una transacción lógica de cinco
etapas sobre backend Memory: Organization, OrganizationSettings, Membership
(organizationAdmin), AuditEntry y ActiveOrganization (selección del tenant).
Ante cualquier fallo se restaura el snapshot completo y no queda ningún dato
huérfano.

## Cambios

### `lib/features/organizations/application/services/organization_provisioning_exceptions.dart`

Errores tipados:

- `ProvisioningFailed(step, cause)` — fallo en cualquier etapa de la provisión
  tras ejecutarse el rollback.
- `DuplicateOrganization` — el slug ya está en uso.
- `RollbackFailed(step, cause)` — fallo al restaurar un snapshot.

### `organization_provisioning_service.dart`

- Nuevo parámetro `onSelectActive` (por llamada o por constructor) que se
  ejecuta **después** de Organization, Settings, Membership y Audit, dentro de
  `try`. Si la selección del tenant falla, se dispara el rollback completo.
- El slug duplicado lanza `DuplicateOrganization` (antes `StateError`).
- El `catch` restaura las cuatro snapshots; si la restauración falla lanza
  `RollbackFailed`; si la provisión falla tras el rollback lanza
  `ProvisioningFailed`.
- Idempotencia por `idempotencyKey` (una sola organización por key) y liberación
  de la key en caso de fallo para reintento seguro.

### `active_organization_controller.dart` (createOrganization)

La selección del tenant activo (membership, organización, settings y roles) se
mueve dentro de la transacción vía `onSelectActive`, de modo que la activación
ocurre únicamente si la provisión completa fue exitosa.

## Tests

En `organization_provisioning_service_test.dart`:

- rollback completo por cada etapa fallida (org, settings, membership, audit);
- fallo de selección del tenant dispara rollback completo (sin datos huérfanos);
- doble submit con key estable → una sola organización;
- slug en uso → `DuplicateOrganization`;
- key fallida se libera para reintento seguro.

En `active_organization_controller_test.dart`:

- `createOrganization` activa el nuevo tenant sólo al éxito (roles incluidos).

## Quality gate

- `dart format`: limpio.
- `flutter analyze`: 0 errores, 0 warnings.
- `flutter test --no-pub`: suite completa en verde (316 tests, 0 skipped).
- `git diff --check`: limpio.

## Pendientes

- SB-023.2C (RLS completa y FKs/índices cross-tenant / bloqueantes 4 y 5).