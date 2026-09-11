# SB-025.2A — Supabase + Auth + Tenant Context (Reporte de Sprint)

- **Rama:** `feature/sb-025-2a-supabase-auth`
- **Base:** `develop/mvp-v0.2` (`b561941`)
- **Fecha:** 2026-09-11
- **Estado:** Validado para auditoría y verificación de producto

---

## 1. Objetivo

Activar la conectividad real con Supabase (`supabase_flutter ^2.17.2`, sprint anticipado por DL-059), manteniendo la matriz de decisiones de SB-021/023:

- Auth remota real (login, restore, refresh, logout, reset, update profile) confinada a infraestructura.
- Datasources Memory como backend por defecto en desarrollo y tests; degradación controlada.
- Estado explícito de "backend/config error" en producción sin configuración válida.
- Repositorios Supabase de organizaciones, settings y membresías conectando el contexto multi-tenant (SB-023) sin introducir interfaces nuevas ni churn en provisioning.
- Cierre de sesión que limpia el tenant activo (sin fuga de datos entre usuarios).

## 2. Alcance entregado

### Dependencia

- `supabase_flutter: ^2.17.2` agregada (SDK confinado a `lib/core/supabase/**` y `supabase_auth_client.dart`).

### Bootstrapping y salud del backend

- `SupabaseClientProvider.initialize()` idempotente con `Supabase.initialize(url, publishableKey, authOptions: FlutterAuthClientOptions(authFlowType: pkce))`.
- `SupabaseInitStatus` (`notInitialized/available/unavailable/failed`) y `AppBackendStatus` (`healthy/degraded/error`).
- `appBackendStatusProvider`: en producción sin configuración o con inicialización fallida ⇒ `error`; desarrollo/tests ⇒ `degraded` (memoria).
- `main.dart` inicializa y configura `SupabaseRemoteStore`; `app.dart` escucha auth y limpia el tenant al desautenticar o ante error.

### Auth remota

- `RemoteAuthUserInfo` + `RemoteAuthSession` con `user` completo.
- `SupabaseAuthClient` (SDK real) traduce errores GoTrue a `AuthException` tipada.
- `SupabaseAuthErrorMapper` puro y testeable (invalidCredentials, emailNotVerified, userDisabled, sessionExpired, networkUnavailable).
- `SupabaseAuthDatasource` construye `AuthUser` completo (email, displayName, avatar, verified, active, createdAt).

### Persistencia remota de tenant (gateways)

- `SupabaseRemoteStore` implementa `OrganizationRemoteGateway` + `MembershipRemoteGateway`.
- Mappers puros snake_case → camelCase (`mapOrganizationRow`, `mapSettingsRow`, `mapMembershipRow`).
- `upsertSettings(onConflict: 'organization_id')` compatible con la fila canónica por tenant (V3);
  la columna legacy `setting_key/setting_value` (V1) se conserva (migración V7).
- Repositorios Supabase de organizaciones, settings y membresías elegidos por providers cuando el cliente está disponible.

### Guard de configuración

- `AppRoutes.configurationError` + `ConfigurationErrorPage` + `resolveAuthRedirect(backendAvailable:)`.
- Solo la página de error es accesible cuando el backend está en estado `error`; `degraded` conserva la navegación de memoria.

## 3. Migración incremental V7

`supabase/migrations/20260910000001_sb025_2a_settings_canonical.sql` (no destructiva):

- `ALTER TABLE organization_settings ALTER COLUMN setting_key DROP NOT NULL` (fila canónica por tenant).
- `ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ`.
- Sin cambios de RLS: la auditoría V3–V6 de SB-023 se mantiene vigente.

## 4. Validación

| Gate | Resultado |
|---|---|
| `dart format` | OK |
| `flutter analyze` | 0 errores, 0 warnings (116 infos, baseline) |
| `flutter test` | **412/412** (386 previos + 26 nuevos) |
| `flutter build web --release` | OK |
| `git diff --check` | OK |

### Tests nuevos (26)

- `supabase_auth_error_mapper_test.dart` — mapeo de errores GoTrue.
- `supabase_remote_store_mappers_test.dart` — mappers de organizaciones, settings y membresías.
- `multi_tenant_v7_settings_contract_test.dart` — contrato de la migración V7.
- `auth_redirect_config_error_test.dart` — guard de configuración.
- `supabase_auth_datasource_test.dart` — datasource con cliente remoto fake.
- `configuration_error_page_test.dart` — página de error de configuración.
- `active_organization_logout_test.dart` — **logout limpia el tenant activo** (test de wiring de la app).

## 5. Correcciones aplicadas durante el desarrollo

- El parámetro `authFlowType` del SDK 2.17.2 quedó dentro de `FlutterAuthClientOptions` (usado en `Supabase.initialize`).
- `Session.refreshToken`/`expiresAt` son nullable en gotrue 2.27.2; se normalizan al contrato.
- El guard del router distinguía `error` de `degraded`: la versión inicial bloqueaba la navegación en tests/dev (9 tests rotos); se corrigió para bloquear solo el estado `error`.

## 6. Siguiente sprint

- **SB-025.2B — Persistencia funcional**: escrituras reales de negocio contra Supabase (memberships `updateStatus/assignRoles`, creación de recursos, sincronización), keys de producción y endurecimiento RLS por feature. Ver `docs/SB-025_2B_PERSISTENCE_READINESS.md`.

## 7. Riesgos y deuda técnica

- Los eventos de auditoría de auth (`AuthAccessAuditor`) validan `organizationId` no vacío; para eventos previos a la resolución del tenant es un gap latente (se evita en tests con un auditor de registro). Se normalizará en SB-025.2B.
- `organization_settings` conserva la columna legacy key/value enmascarada (documentada en V7).
- Las escrituras de membresías (`updateStatus`, `assignRoles`, `save`) lanzan `UnsupportedError` hasta SB-025.2B.