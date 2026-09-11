# SB-025.2A — Arquitectura de Supabase, Auth y Tenant Context

## 1. Principios

1. **SDK confinado.** `supabase_flutter` solo se importa dentro de `lib/core/supabase/**` y `lib/features/authentication/data/datasources/supabase/supabase_auth_client.dart`. El resto del código habla con contratos propios.
2. **Degradación controlada, no silenciosa.** Sin configuración remota válida en `development`/tests ⇒ memoria; en `production` ⇒ estado de error explícito con guard del router.
3. **Decisiones de SB-021/023 intactas.** No se introducen interfaces de datasource; se agregan repositorios Supabase concretos que los providers eligen cuando el cliente está disponible.
4. **seguridad: RLS como barrera final.** El cliente anónimo solo lee su propia membresía/organización; las escrituras de tenant pasan por los RPCs `SECURITY DEFINER` de V4/V6.

## 2. Bootstrap

```
main
 ├─ WidgetsFlutterBinding.ensureInitialized()
 ├─ await SupabaseClientProvider.initialize()
 │    ├─ sin config válida        → unavailable (memoria) / error (producción)
 │    ├─ Supabase.initialize(...) → available
 │    └─ excepción               → failed (error)
 └─ if isAvailable: SupabaseRemoteStore.configure(client)
      └─ runApp(UncontrolledProviderScope(routerContainer, StreamBasquetApp))
```

- `appBackendStatusProvider` consume `SupabaseInitStatus` + entorno para `healthy | degraded | error`.
- `app_router` lee `appBackendStatusProvider` y pasa `backendAvailable` a `resolveAuthRedirect`.

## 3. Capa de autenticación

| Capa | Tipo | Ubicación |
|---|---|---|
| `RemoteAuthClient` | contrato (sin SDK) | `data/datasources/supabase/remote_auth_client.dart` |
| `RemoteAuthUserInfo` / `RemoteAuthSession` / `RemoteAuthUserUpdate` | DTOs remotos | ídem |
| `SupabaseAuthClient` | implementación SDK | `data/datasources/supabase/supabase_auth_client.dart` |
| `SupabaseAuthErrorMapper` | mapeo puro de errores | ídem |
| `SupabaseAuthDatasource` | adapta `RemoteAuthClient` → `AuthDataSource` | `data/datasources/supabase/supabase_auth_datasource.dart` |

Flujo de sesión: `signInWithPassword → AuthController.signIn → AuthState.authenticated`.
Cierre: `signOut → AuthState.unauthenticated → app.dart listener → ActiveOrganizationController.clear()`.

## 4. Capa de persistencia de tenant (gateways)

- `OrganizationRemoteGateway` (`supabase_organization_datasource.dart`) + `MembershipRemoteGateway` (`membership_remote_gateway.dart`).
- `SupabaseRemoteStore` (core) implementa ambos; `configure(client)` en el arranque.
- Métodos: `selectOrganizationById/BySlug`, `selectOrganizationsForUser` (via memberships + `inFilter`), `insert/updateOrganization`, `selectSettings`, `upsertSettings(onConflict: organization_id)`, `selectByUser`.

### Mappers (puros, testeables)

- `mapOrganizationRow` / `mapSettingsRow` / `mapMembershipRow`: snake_case → camelCase, sin valores nulos, listas/módulos y flags normalizados.
- `OrganizationMembership.fromJson` soporta `status` por nombre (con fallback a `active`) y `role_codes` como lista.

## 5. Repositorios Supabase

| Repositorio | Contrato | Configuración |
|---|---|---|
| `SupabaseOrganizationRepository` | `OrganizationRepository` | datasource + `SupabaseClient` |
| `SupabaseOrganizationSettingsRepository` | `OrganizationSettingsRepository` | datasource |
| `SupabaseMembershipRepository` | `MembershipRepository` | `SupabaseRemoteStore.instance` |

Los providers (`organization_providers.dart`, `authorization_providers.dart`, `auth_providers.dart`) seleccionan la implementación cuando `SupabaseClientProvider.isAvailable`; de lo contrario memoria (default de dev/tests).

## 6. Router y configuración

- `AppRoutes.configurationError` + `ConfigurationErrorPage`.
- `resolveAuthRedirect(backendAvailable:)`: con `backend=false` solo la página de configuración es accesible; con `degraded` la navegación de memoria se conserva.

## 7. Migraciones

- V7 `20260910000001_sb025_2a_settings_canonical.sql`: `setting_key DROP NOT NULL` + `updated_at` para la fila canónica de settings por tenant (no destructiva).

## 8. Flujo de configuración típico (producción)

```
--dart-define=APP_ENV=production \
--dart-define=SUPABASE_URL=https://<ref>.supabase.co \
--dart-define=SUPABASE_ANON_KEY=<anon-key>
```

Sin esos defines en producción la app deriva a `ConfigurationErrorPage` (nunca a memoria).

## 9. Pendientes explícitos para SB-025.2B

- Escrituras de membresías (`updateStatus`, `assignRoles`, `save`) actualmente `UnsupportedError`.
- Endurecimiento RLS por feature (matches, rosters, etc.).
- Normalización de eventos de auditoría previos a la resolución del tenant.
- Claves de producción y entorno de staging.