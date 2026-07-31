# SB-021 Audit Report — Persistence & Backend

## Estado

**Resultado: GO con correcciones aplicadas**

- Rama auditada: `feature/sb-021-persistence-backend`
- HEAD al inicio de auditoría: `9ffa4c0`
- Base: `develop/mvp-v0.2`
- Auditoría independiente sobre el objeto de trabajo SB-021 (sin push ni merge
  hasta validación final del Product Owner).

## Alcance auditado

- `supabase/migrations/20260730000001_initial_schema.sql`
- `lib/core/supabase/*` (config, client, datasource helper, barrel)
- `lib/features/*/data/datasources/supabase/*` (12 datasources)
- `lib/features/*/data/repositories/supabase/*` (repositorios Supabase)
- `lib/features/audit/**` (entidad, repositorios, datasources, tests)
- `.env.example`, `.gitignore`
- `docs/architecture/SB021_BACKEND_ARCHITECTURE.md`

## Hallazgos

### Críticos (corregidos)

1. **`organization_id` faltante en 4 tablas referenciadas por políticas**
   - `permissions`, `public_match_snapshots`, `public_match_events` y
     `remote_sync_sessions` no tenían columna `organization_id`, pero el bloque
     DO de políticas generaba `tenant_isolation_*` sobre ellas.
   - Consecuencia: la migración NO era aplicable (error
     `column "organization_id" does not exist`).
   - Corrección: se agregó `organization_id UUID NOT NULL REFERENCES
     organizations(id) ON DELETE CASCADE` a las 4 tablas.

2. **`remote_sync_sessions` sin RLS**
   - No estaba en la lista de `ALTER TABLE ... ENABLE ROW LEVEL SECURITY` y no
     recibía políticas. Consecuencia: exposición total de sesiones de sync.
   - Corrección: RLS habilitada, columna `organization_id` agregada, incluida
     en el bloque DO de políticas.

3. **`audit_logs` mutable por clientes**
   - El bloque DO generaba UPDATE y DELETE para `audit_logs`, rompiendo la
     integridad del registro de auditoría.
   - Corrección: `audit_logs` fuera del bloque DO; políticas explícitas
     append-only (SELECT + INSERT por tenant, sin UPDATE/DELETE).

4. **Recursión RLS en `auth.current_user_org_ids()`**
   - La función consulta `memberships`, que tiene RLS con políticas que a su
     vez llaman a la misma función (recursión infinita).
   - Corrección: `SECURITY DEFINER` con `SET search_path = public, auth`.

5. **`admin_access FOR ALL USING (true)` en `organizations`**
   - Permitía a CUALQUIER usuario autenticado leer/escribir/borrar cualquier
     organización.
   - Corrección: política eliminada; `organizations` queda con solo
     `org_isolation_select` (lectura por membresía). Escritura institucional
     pendiente de SB-022/SB-023 vía path privilegiado.

6. **`supabaseServiceRoleKey` en config y `.env.example`**
   - Clave de rol de servicio presente aunque ficticia. Riesgo de patrón
     peligroso si alguien la replica con un valor real.
   - Corrección: eliminada de `SupabaseConfig` y `.env.example`; `.env` ahora
     en `.gitignore`.

### Importantes (documentados como deuda)

- **FKs cross-tenant**: `teams.club_id`, `players.team_id`, etc. no validan que
  padre e hijo pertenezcan a la misma organización. Con RLS tenant a nivel fila
  no hay fuga de datos, pero puede haber referencias cruzadas. Riesgo a tratar
  en SB-023 (membresías/participación).
- **`organizations` sin escritura RLS**: bloquea creación de organizaciones por
  clientes. Intencional hasta SB-022.
- **`search_path` en funciones**: la función helper declara `search_path` fijo;
  el trigger `update_updated_at_column()` no lo declara (déficit menor).
- **Comentario SQL contradictorio eliminado**: el reporte original afirmaba
  políticas `admin_access` que ya no existen.

## Verificaciones realizadas

- 26 `CREATE TABLE`, 21 `CREATE TYPE`, 26 tablas con RLS habilitada, 36 índices,
  2 funciones, 5 políticas explícitas + 96 generadas en DO block.
- Las 24 tablas del bloque DO contienen `organization_id` (verificación
  automática por tabla).
- Sin `DROP`, sin `TRUNCATE`, sin secretos, sin `USING (true)` en tablas tenant.
- Sin imports de `supabase_flutter` en `lib/features/*/domain/`; sin acceso a
  datasources desde presentation; sin `String.fromEnvironment` en dominios.
- `flutter analyze`: 0 errors, 0 warnings, 40 infos (todas pre-existentes).
- `flutter test --enable-impeller`: 179/179 tests, 0 skipped.
- `dart format --set-exit-if-changed .`: sin cambios pendientes.

## Correcciones de seguridad/robustez aplicadas en esta auditoría

| Archivo | Cambio |
|---------|--------|
| `supabase/migrations/20260730000001_initial_schema.sql` | `organization_id` en 4 tablas; RLS + políticas para `remote_sync_sessions`; `audit_logs` append-only; `SECURITY DEFINER` en helper; eliminación de `admin_access USING (true)` |
| `lib/core/supabase/supabase_config.dart` | Removido `supabaseServiceRoleKey` |
| `.env.example` | Removido `SUPABASE_SERVICE_ROLE_KEY` |
| `.gitignore` | Agregado `.env` |

## Recomendaciones para SB-022/SB-023

- Implementar autenticación real antes de habilitar escritura institucional.
- Agregar path privilegiado (service role o edge function) para organización,
  roles y membresías.
- Validar RLS en integración real con PostgreSQL.
- Considerar FKs compuestas `(organization_id, parent_id)` para integridad
  cross-tenant.

## Conclusión

La infraestructura SB-021 es sólida en arquitectura (Repository/DataSource,
tenant isolation, auditoría centralizada) y cumple la calidad mínima del
repositorio. Las correcciones de esta auditoría hacen la migración aplicable y
cierran los huecos de seguridad críticos. El sprint queda **APROBADO** con las
correcciones incluidas.
