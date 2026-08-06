# SB-022 Report — Authentication & Authorization

## Resumen

Se implementó la autenticación y autorización del MVP: feature `authentication`
completa (login, logout, sesiones, restauración de sesión, forgot password,
controlador tipado con estados loading/error/empty/success) y feature
`authorization` (catálogo de permisos, 8 roles de sistema, matriz
deny-by-default, servicio de autorización, repositorios, datasources Memory y
contexto de organización activa). Se agregó un guard de rutas centralizado y
testeable, se conectó el splash a la restauración de sesión y se creó la
migración SQL incremental `20260731000002_auth_authorization.sql` que extiende
la V1 sin modificarla.

## Alcance del sprint (Master Plan V1, SB-022)

- login;
- logout;
- sesiones;
- roles;
- permisos;
- guards.

## Decisiones clave

- **Auth tipada sin SDK** (DL-060): dominio con `AuthUser`, `AuthSession`,
  `UserProfile`, `AuthStatus`, `SessionStatus`, `AuthFailureType` y
  `AuthException`. `RemoteAuthClient` abstrae el gateway de Supabase sin
  depender de `supabase_flutter` (mantiene DL-059).
- **Autorización deny-by-default** (DL-061): `AuthorizationMatrix` asocia roles
  → permisos explícitos; el servicio niega por defecto, niega usuarios
  inactivos, membresías no activas y organizaciones incoherentes. `super_admin`
  es bypass en los guards, no en la matriz.
- **Guard centralizado** (DL-062): `resolveAuthRedirect` es una función pura;
  el router usa `routerRefresh` como `refreshListenable` y un
  `routerContainer` global (ProviderContainer) con `UncontrolledProviderScope`.

## Archivos creados

| Archivo | Propósito |
|---------|-----------|
| `lib/features/authentication/domain/enums/*.dart` | AuthStatus, SessionStatus, AuthFailureType |
| `lib/features/authentication/domain/entities/*.dart` | AuthUser, AuthSession, UserProfile |
| `lib/features/authentication/domain/exceptions/auth_exception.dart` | Excepción tipada |
| `lib/features/authentication/domain/repositories/auth_repository.dart` | Contrato AuthRepository |
| `lib/features/authentication/data/datasources/auth_data_source.dart` | Contrato AuthDataSource |
| `lib/features/authentication/data/datasources/memory/memory_auth_datasource.dart` | Datasource Memory testable (clock, seeds, fallos inyectables) |
| `lib/features/authentication/data/datasources/supabase/remote_auth_client.dart` | Gateway remoto abstraído |
| `lib/features/authentication/data/datasources/supabase/supabase_auth_datasource.dart` | Datasource Supabase |
| `lib/features/authentication/data/models/*.dart` | AuthUserModel, AuthSessionModel |
| `lib/features/authentication/data/repositories/auth_repository_impl.dart` | Repositorio impl |
| `lib/features/authentication/data/core/auth_clock.dart` | Reloj inyectable |
| `lib/features/authentication/application/controllers/auth_controller.dart` | Controlador de auth |
| `lib/features/authentication/application/providers/auth_providers.dart` | Providers (memory por defecto) |
| `lib/features/authentication/application/services/auth_access_auditor.dart` | Auditoría de acceso (feature audit) |
| `lib/features/authentication/presentation/pages/login_page.dart` | Login (DS) |
| `lib/features/authentication/presentation/pages/forgot_password_page.dart` | Forgot password |
| `lib/features/authentication/presentation/pages/session_expired_page.dart` | Sesión expirada |
| `lib/features/authorization/domain/enums/*.dart` | MembershipStatus, PermissionAction |
| `lib/features/authorization/domain/entities/*.dart` | Permission, Role, OrganizationMembership |
| `lib/features/authorization/domain/catalog/permission_catalog.dart` | ~36 permisos |
| `lib/features/authorization/domain/catalog/role_catalog.dart` | 8 roles de sistema |
| `lib/features/authorization/domain/catalog/authorization_matrix.dart` | Matriz rol → permisos |
| `lib/features/authorization/domain/services/authorization_service.dart` | Servicio deny-by-default |
| `lib/features/authorization/domain/repositories/*.dart` | Contratos (membership, role, permission) |
| `lib/features/authorization/data/datasources/memory/*.dart` | Datasources Memory |
| `lib/features/authorization/data/repositories/*.dart` | Repos impl |
| `lib/features/authorization/application/controllers/*.dart` | ActiveOrganizationState, Controller |
| `lib/features/authorization/application/providers/authorization_providers.dart` | Providers |
| `lib/features/authorization/presentation/pages/forbidden_page.dart` | Acceso denegado |
| `lib/features/authorization/presentation/pages/organization_access_required_page.dart` | Selección de organización |
| `lib/core/router/auth_redirect.dart` | Guard puro + rutas públicas + permisos por ruta |
| `lib/core/router/router_container.dart` | ProviderContainer global + refresh |
| `supabase/migrations/20260731000002_auth_authorization.sql` | Migración incremental |

## Archivos modificados

| Archivo | Cambio |
|---------|--------|
| `lib/core/router/app_routes.dart` | Nuevas rutas (forgot-password, session-expired, forbidden, organization-access-required) |
| `lib/core/router/app_router.dart` | `refreshListenable`, redirect con guards, nuevas rutas |
| `lib/main.dart` | `UncontrolledProviderScope(container: routerContainer)` |
| `lib/app/app.dart` | `ref.listen` de auth y org activa → `routerRefresh.refresh()` |
| `lib/features/splash/presentation/pages/splash_page.dart` | Restaura sesión en postFrame |
| `lib/features/authentication/authentication.dart`, barrels | Re-export de la feature |

## Legacy eliminado

- `auth_user.dart`/`role.dart`/`notification.dart`/`subscription.dart` legacy
  del dominio de authentication
- `domain/usecases/*` legacy
- `auth_remote_data_source.dart` y `auth_repository_impl.dart` legacy
- `Player.teamId` conservado como legacy transitorio (fuente de verdad sigue
  siendo `RosterMembership`)

## Migración SQL (incremental sobre V1)

`20260731000002_auth_authorization.sql` agrega:

- Enums `membership_status`, `session_status`, `permission_action`
- Tablas `user_profiles`, `auth_sessions`, `permission_catalog`,
  `role_catalog`, `role_permissions`
- Columnas incrementales en `memberships` (`status`, `role_codes TEXT[]`)
- Seeds de permisos y roles del catálogo
- Funciones `auth.current_user_permission_codes()`,
  `auth.has_permission()`, `auth.is_super_admin()`
- RLS incremental: catálogos solo lectura para autenticados

## Tests

| Archivo | Cobertura |
|---------|-----------|
| `test/features/authentication/data/memory_auth_datasource_test.dart` | SignIn, restore, refresh, signOut, fallos inyectables |
| `test/features/authorization/domain/authorization_catalog_test.dart` | Catálogo, roles, matriz, servicio |
| `test/features/authorization/data/memory_membership_datasource_test.dart` | CRUD membresías |
| `test/core/router/auth_redirect_test.dart` | Guard: públicas, transitorias, login, org, super_admin, permisos |

## Validación

- `flutter analyze`: 0 errors, 0 warnings, 37 infos (todas pre-existentes o
  de estilo; baseline SB-021: 40 infos)
- `flutter test`: 227/227 passed (179 legacy + 48 nuevos), 0 skipped
- `dart format`: 0 cambios tras formatear
- `git diff --check`: limpio

## Deuda técnica

- Datasources Memory son el backend por defecto; Supabase Auth real requiere
  integrar el SDK (post SB-023)
- Las páginas de auth usan proveedor de memoria: el login real requiere la
  integración remota
- `organizations` sigue siendo solo lectura; escritura institucional queda en
  SB-023

## Riesgos

- Las políticas RLS nuevas dependen de `auth.current_user_org_ids()` de la
  migración V1 (pendiente de validar contra Supabase real)
- El `routerContainer` global exige que los tests que usan `appRouter`
  configuren el mismo container; los tests legacy pasan sin cambios

## Fuente de verdad

- `RosterMembership` sigue siendo la fuente de verdad de pertenencia deportiva
  jugador ↔ equipo/temporada
- `OrganizationMembership` es la fuente de verdad de relación usuario ↔
  organización y roles
