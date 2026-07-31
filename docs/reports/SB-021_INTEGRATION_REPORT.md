# SB-021 Integration Report — Persistence & Backend

## Resumen

Integración de SB-021 auditado en la rama canónica `develop/mvp-v0.2`, junto
con el Master Plan MVP v1.0. La rama canónica quedó con el sprint completo
(incluyendo el commit de auditoría `39be270`), documentación consolidada y
quality gate verde.

## Commits

| Hito | Commit |
|------|--------|
| Commit base (HEAD previo de develop) | `3784d12` |
| Master Plan V1 integrado (merge) | `410201d` |
| Commit original SB-021 | `bdc17cd` |
| Commit de estabilización SB-021 | `9ffa4c0` |
| Commit de auditoría SB-021 | `39be270` |
| Commit de merge SB-021 | `b592084` |
| Commit documental final (este reporte) | pendiente |

## Orden de integración

1. **Verificación inicial**: rama funcional en `39be270`, base `develop/mvp-v0.2`
   en `3784d12`, commit de auditoría pertenece a la rama SB-021, working trees
   limpios, `main` intacta, sin merge/rebose en curso. ✅
2. **Master Plan**: `docs/MASTER_PLAN_V1.md` no estaba en develop. Se integró
   `docs/master-plan-v1` (`de0c5c7`) mediante `git merge --no-ff` → `410201d`.
   ✅
3. **Validación de base**: `flutter analyze` 0 errors / 0 warnings / 40 infos.
   Suite estándar 178/179 con 1 fallo pre-existente de tooling SkSL/Vulkan
   (shader `ink_sparkle.frag`) que también falla en el backup `3784d12`;
   confirmado no-regresión. Tras `flutter clean` la suite estándar pasa 179/179.
4. **Backup**: `backup/pre-sb-021-integration` en `3784d12`. No publicado.
5. **Merge SB-021**: `git merge --no-ff feature/sb-021-persistence-backend`
   → `b592084`. Sin conflictos.
6. **Auditoría post-merge de seguridad**: sin secretos, sin marcadores,
   `.env` ignorado, `.env.example` con solo valores ficticios. `USING (true)`
   restante únicamente en `public_match_snapshots` y `public_match_events`
   (SELECT público para live scores, justificado). `audit_logs` append-only.
   `remote_sync_sessions` con RLS. Helper de organizaciones con `SECURITY
   DEFINER` y `search_path = public, auth`.
7. **Validación de migración**: 26 tablas, 21 enums, 26 tablas con RLS, 36
   índices, 5 políticas explícitas + 96 generadas en bloque DO, 2 funciones,
   0 `DROP`. Las 24 tablas del bloque DO contienen `organization_id`
   (verificación automática). Contrato validado localmente; despliegue remoto
   en Supabase pendiente.
8. **Quality gate**: `flutter clean`, `pub get`, `dart format`
   (0 changed), `flutter analyze` (0 errors/0 warnings/40 infos), suite
   estándar 179/179, suite con Impeller 179/179, `git diff --check` limpio,
   sin unmerged, sin archivos generados.

## Conflictos y resoluciones

### Master Plan (`410201d`)

- **AI_MEMORY.md**: se combinaron las decisiones SB-021 (Supabase objetivo,
  SQL versionado, auditoría) con la visión del Master Plan (tenant isolation,
  web-first, SB-022 a SB-025).
- **docs/DECISION_LOG.md**: conflicto de numeración DL. Se conservaron ambas
  series: decisiones comerciales/estrategia SB-020 como DL-052 a DL-055
  (Definición del alcance comercial, Separación MVP/post-MVP, Estrategia
  multi-tenant, Priorización web-first) y decisiones técnicas SB-021 como
  DL-056 a DL-058 (Supabase RLS, Auditoría, SQL versionado). DL-051 (Master
  Plan) conservado.
- **ROADMAP.md**: se conservó la versión rica del Master Plan (tabla de
  sprints) y se actualizó para marcar SB-017 a SB-021 como completados y
  SB-022 a SB-025 como restantes.
- **CURRENT_PROJECT_STATE.md**: actualizado a v5.0 con SB-021 integrado,
  179 tests y roadmap SB-022 a SB-025.
- **docs/README.md**: conservada la versión índice rica del Master Plan y
  actualizada con SB-021 (reportes, auditoría, integración, arquitectura) y
  DL-001 a DL-059.

### Merge SB-021 (`b592084`)

- Sin conflictos. Auto-merge en `docs/DECISION_LOG.md`; se corrigió la
  numeración de DL-055 duplicado: la decisión "Exclusión de supabase_flutter"
  (SB-021) pasó a **DL-059**.

## Migración SQL (inventario)

| Métrica | Valor |
|---------|-------|
| Tablas | 26 |
| Enums | 21 |
| Tablas con RLS habilitada | 26 |
| Índices | 36 |
| Políticas explícitas | 5 (`org_isolation_select`, `public_snapshots_select`, `public_events_select`, `audit_logs_tenant_select`, `audit_logs_tenant_insert`) |
| Políticas generadas (DO block) | 96 (4 × 24 tablas) |
| Funciones | 2 (`update_updated_at_column`, `auth.current_user_org_ids`) |
| Triggers | 17 (DO block, `updated_at`) |
| DROP / TRUNCATE | 0 |

## RLS

- Tenant isolation por `organization_id` en todas las tablas institucionales.
- Helper `auth.current_user_org_ids()` con `SECURITY DEFINER` y `search_path`
  fijo (sin recursión RLS sobre `memberships`).
- `audit_logs` append-only: SELECT + INSERT por tenant, sin UPDATE/DELETE.
- Live scores públicos: SELECT `USING (true)` solo en `public_match_snapshots`
  y `public_match_events`; escrituras tenant-isoladas.
- `organizations`: solo lectura por membresía; escritura institucional
  pendiente de SB-022/SB-023.

## Providers

- `SupabaseClientProvider` (lazy, `isAvailable` gate), `supabaseInitializedProvider`.
- `supabaseAuditRepositoryProvider` / `auditRepositoryProvider`.
- Datasources Memory por defecto en tests/desarrollo; Supabase intercambiables
  según `SupabaseClientProvider.isAvailable`.
- Sin dependencia `supabase_flutter` (DL-059, Opción A).

## Validación

- `flutter analyze`: 0 errors, 0 warnings, 40 infos (todas pre-existentes).
- `flutter test --reporter expanded`: 179/179 passed, 0 skipped.
- `flutter test --enable-impeller`: 179/179 passed (validación adicional).
- `dart format --set-exit-if-changed .`: 0 changed.
- `git diff --check`: limpio.
- Nota: en Flutter 3.44.x Windows la suite estándar puede fallar 1 test de
  shader (SkSL/Vulkan) si hay caché stale; tras `flutter clean` pasa 179/179.
  Se ejecuta la suite estándar como validación primaria.

## Seguridad

- Sin `SUPABASE_SERVICE_ROLE_KEY` ni `supabaseServiceRoleKey` en código ni
  `.env.example`.
- `.env` en `.gitignore`.
- `audit_logs` sin UPDATE/DELETE ordinario.
- `remote_sync_sessions` con RLS.
- Tablas institucionales con `organization_id`.
- `USING (true)` restante solo en live scores públicos (documentado).

## Deuda aceptada

- `supabase_flutter` no integrado (Opción A, DL-059).
- Datasources Supabase con métodos placeholder (scaffold).
- Control Table datasource Supabase con implementación parcial.
- Remote Sync datasources Supabase pendientes de migrar.
- Escritura institucional (organizaciones, roles, membresías) requiere path
  privilegiado hasta SB-022/SB-023.
- FKs cross-tenant sin restricción compuesta (riesgo SB-023).
- Tests de integración con PostgreSQL real no implementados.
- Duplicado pre-existente DL-047 (deuda documental, no del merge).

## Readiness SB-022

- Infraestructura preparada: migraciones SQL, RLS endurecida, auditoría.
- Pendiente: Auth real, guard de rutas, escritura institucional, validación
  RLS en integración real, FKs cross-tenant.
- SB-023 responsable del aislamiento multi-tenant completo.
