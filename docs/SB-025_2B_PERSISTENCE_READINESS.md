# SB-025.2B — Readiness: Persistencia funcional sobre Supabase

> Documento de preparación del siguiente sprint. Recoge lo que separa a SB-025.2A
> (conectividad + auth + tenant context) de la persistencia de negocio real.

## 1. Qué queda pendiente tras SB-025.2A

### Escrituras de membresías

- `SupabaseMembershipRepository.updateStatus`, `assignRoles` y `save` lanzan `UnsupportedError` por diseño. SB-025.2B debe implementarlas contra RLS/RPCs (V4/V6): `auth.can_tenant_operation`, `provision_organization`, `auth.has_org_role`.
- Gestión de roles de membresía (invite/activate/disable) con `role_codes TEXT[]` y estado `invited`.

### Persistencia de recursos de negocio

- Datasources Memory por feature (players, teams, clubs, matches, rosters, seasons, live events) reemplazados por repositorios Supabase similares a los de organizaciones/membresías.
- Política de sincronización offline (`remote_sync`) y outbox persistente contra Postgres (reemplazo de `sync_outbox_memory`).

### RLS por feature

- Políticas para tablas de negocio (matches, rosters, seasons, players, clubes) enganchadas a `memberships` y `role_codes`, sin `USING(true)`.
- Continúa la auditoría de SB-023; V7 (settings canónico) queda como primera migración incrementar de esta línea.

## 2. Decisiones ya tomadas que SB-025.2B hereda

- RLS deny-by-default + RPCs `SECURITY DEFINER` con `search_path public, pg_temp` (V4–V6).
- `OrganizationMembership` como fuente de verdad de la relación usuario ↔ organización.
- La fila `organization_settings` es única por tenant (V7 habilita el upsert canónico).
- El SDK queda confinado a `core/supabase/**` y a los clientes remotos específicos.

## 3. Criterios de aceptación sugeridos

1. Login/restore/logout reales contra un proyecto Supabase dev funcionan de extremo a extremo.
2. Un admin de organización puede crear recursos de negocio y persisten en Postgres (verificable en consola).
3. Un usuario ajeno a la organización no puede leer ni escribir los recursos del tenant (RLS).
4. La app degrada a memoria en tests/desarrollo sin romper la suite completa.
5. `flutter analyze` 0 errores/0 warnings, `flutter test` verde, `flutter build web --release` OK.

## 4. Riesgos

- Requiere un proyecto Supabase de desarrollo para validación manual; la suite `test/remote/` se ejecutará con `SUPABASE_URL`/`SUPABASE_ANON_KEY` (skipped sin ellas).
- Los eventos de auditoría previos a la resolución del tenant deben normalizarse (hoy validan `organizationId` no vacío).
- Migración de datos de los mocks hacia Postgres sin romper tests de memoria.