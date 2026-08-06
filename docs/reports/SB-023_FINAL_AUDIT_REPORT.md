# Auditoría final SB-023 — Multi-tenant Organizations

Fecha: 2026-08-08
Rama: `feature/sb-023-multi-tenant`
Commits audiados: `e34d4b8` (2A), `e0e744c` (2B), `3638912` (2C)
Commit de esta auditoría: `fix: close SB-023 final audit findings`

## Resultado ejecutivo

**GO PARA INTEGRACIÓN SB-023.** Se auditaron los 5 criterios estrictos y las
verificaciones adicionales. Se detectaron y corrigieron defectos reales en esta
misma auditoría (commit separado), se agregaron tests por cada corrección y el
quality gate quedó 0 errores, 0 warnings, 335/335 tests. La validación remota de
Supabase sigue fuera de alcance y la migración de settings key/value queda
documentada como pendiente aceptado.

## Resumen de correcciones (commit `fix: close SB-023 final audit findings`)

| Área | Defecto detectado | Corrección | Test |
|---|---|---|---|
| Provisioning/RLS (SQL) | El RPC `provision_organization` creaba la membresía admin con `role_codes='{}'`, por lo que `auth.can_tenant_operation()` denegaba TODAS las escrituras del admin recién provisionado | Migración V6: `role_codes = ARRAY['organization_admin']` | `multi_tenant_final_audit_role_codes_contract_test.dart` |
| Repositories/providers | `RemoteSyncControllerProvider` estaba keyed sólo por `matchId` y dependía del tenant sólo condicionalmente → podía cachear la sesión de un tenant anterior | `build` ahora hace `ref.watch(activeOrganizationIdProvider)` incondicional y usa ese tenant | `remote_sync_tenant_isolation_test.dart` |
| Provisioning/controller | `createOrganization` no restauraba el contexto al fallar (quedaba `isLoading` para siempre) y con versión obsoleta saltaba la selección sin rollback | try/catch restaura el estado previo; la selección obsoleta lanza para que el servicio revierta todo | `active_organization_controller_test.dart` |
| organizationId | `Competition` y `Tournament` no llevaban `organizationId` (inconsistencia con el schema `competitions` tenant-scoped) | `organizationId` no-nullable, validado, en equality/JSON | `competition_tournament_tenant_test.dart` |
| organizationId | `Role.copyWith` permitía transferir el tenant (`organizationId` param) | copyWith ya no expone `organizationId` (tenant inamovible) | `role_copywith_tenant_test.dart` |

## Criterios auditados

### 1. Repositories tenant-aware — PASA
Todas las entidades institucionales (clubs, categorías, teams, players, persons,
seasons, rosters, roster_memberships, matches, convocations, control_table,
match_events, live, remote_sync, authorization) exigen `organizationId` en
consultas y mutaciones. Los datasources Memory y Supabase filtran por
`organizationId` antes de devolver y lanzan `CrossTenantAccessDenied` sobre IDs
de otro tenant. Se corrigió la única excepción encontrada en providers
(`RemoteSyncController`). Organizations/roles/permission siguen siendo un
catálogo global por diseño.

### 2. organizationId — PASA (con deuda documentada)
No nullable, no vacío (validación runtime `requireOrganizationId`), inmutable,
presente en equality/JSON/mocks. `fromJson` lanza `TenantContextRequired` si
falta el tenant (deny-by-default) excepto en la raíz `Organization` (usa
`assert` + id vacío) — se documenta como aceptado: el id raíz es el tenant y
cualquier uso posterior a través de memberships valida `organizationId`
(no vacío). Se corrigieron `Competition`, `Tournament` y `Role.copyWith`.
`ControlTablePlayer` ya contenía `organizationId` (confirmado, resuelto).

### 3. Provisioning — PASA
`OrganizationProvisioningService` crea Organization + Settings + Membership
(nunca `super_admin`, sólo `organizationAdmin`) + Audit y ejecuta la SELECCIÓN
dentro del try (vía `onSelectActive`), antes de retornar — el hallazgo previo
de selección fuera de la transacción quedó resuelto. Rollback de las 4
colecciones ante cualquier fallo (snapshot/restore), idempotencia por
`idempotency key + SlugValidator (DuplicateOrganization)`, sin huérfanos. Se
corrigió el controlador para restaurar el estado previo en fallo y revertir si
el tenant cambió. El RPC SQL es transaccional (`plpgsql`), `SECURITY DEFINER`,
`search_path = public, pg_temp`, `auth.uid()`, y ahora fija `role_codes`.

### 4. RLS — PASA
- membresía activa + tenant activo (`auth.has_active_membership`);
- viewer read-only;
- `organizationAdmin` write (matriz `auth.can_tenant_operation` + `has_org_role`);
- coach/tableOfficial limitados por tabla;
- sin autoescalada (`user_id is distinct from auth.uid()`);
- roles de sistema protegidos (`roles_manage_non_system_*`, `is_system` inmutable);
- audit append-only (revoke INSERT/UPDATE/DELETE);
- `SECURITY DEFINER` con `search_path = public, pg_temp` (incluye la función
  legacy `log_organization_created`);
- sin `USING(true)` institucional.
Se corrigió la brecha que bloqueaba las escrituras del admin provisionado
(`role_codes`).

### 5. FKs cross-tenant — PASA
Constraints compuestas críticas declaradas (V3/V4), UNIQUE parent
`(organization_id, id)`, índices child `(organization_id, foreign_id)` para
todas las relaciones (V5), tipos/orden correctos con `organization_id` a la
izquierda. Sin relaciones críticas pendientes en migración.

## Verificaciones adicionales

- **Módulos:** bloquean rutas y providers (`requireActiveModule`,
  `OrganizationModuleAccessService`); verificadas en tests de providers/¡guards.
- **Branding y caché A/B/A:** providers de branding aislados por tenant; cache
  con claves por organización; invalidation al switch (patrón estándar en notifiers).
- **Audit events:** catálogo 16 eventos; registro local (append-only) y
  provisioning/switch/clear auditan.
- **Documentación honesta:** la reauditoría previa (NO-GO) no se sobrescribe;
  este reporte la reemplaza como evidencia vigente con un GO respaldado en
  correcciones y tests.
- **Settings key/value → fila por tenant:** pendiente documentado (ver Pendientes aceptados).
- **Validación Supabase remota:** sigue fuera de alcance (pendiente aceptado).

## Pendientes aceptados (no bloqueantes)

1. Migración de settings key/value preexistentes a una fila por tenant
   (`organization_settings_org_unique_idx`) — pendiente para el despliegue remoto.
2. Validación RLS sobre base local/remota real con identidades (cobertura
   actual es estructural/testual de contrato).
3. `Organization.fromJson` usa id del tenant por assert + `''` silencioso
   (deny-by-default a nivel root); mitigado en el uso.
4. `SupabaseControlTableDatasource` no implementa `createOrGet`/`watchByMatchId`
   (no hay repositorio Supabase wired hoy; Memory sí completa).

## Tests

- 335/335 aprobados, 0 failed, 0 skipped.
- 13 tests nuevos por las correcciones de esta auditoría.
- `flutter analyze`: 0 errores, 0 warnings, 96 infos (baseline preexistente).
- `dart format`: sin cambios pendientes. `git diff --check`: limpio.

## Decisión

**GO PARA INTEGRACIÓN SB-023.**