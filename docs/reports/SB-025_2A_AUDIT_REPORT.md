# SB-025.2A — Informe de Auditoría (cierre de hallazgos)

**Fecha:** 2026-09-20
**Proyecto:** Stream Básquet Flutter V1
**Rama auditada:** `feature/sb-025-2a-supabase-auth`
**Worktree:** `C:\Users\pablo\AppData\Local\Temp\opencode\sb025-2a`

---

## Resumen ejecutivo

La auditoría de SB-025.2A (Supabase Auth + Tenant Context) se completó. Se
encontró y corrigió un defecto bloqueante del bootstrap (la app quedaba
atascada en `/` tras la restauración de sesión) junto con tres hallazgos
adicionales (identidad obsoleta en el datasource, limpieza de tenant en cambio
de usuario y que la auditoría de acceso rompía signIn/restore en producción).
Se agregaron 8 tests de regresión. Todas las validaciones del quality gate
pasaron.

| Campo | Resultado |
| --- | --- |
| Commit auditado | `d939ecf` — `feat: implement SB-025.2A Supabase auth and tenant context` |
| Commit de corrección | `8647093` — `fix: close SB-025.2A audit findings` |
| Supabase init | OK: `initialize()` idempotente (guard `_initialized`), único punto de entrada en `main.dart`, `AuthFlowType.pkce`, `publishableKey`, sin init accidental en tests. |
| Backend status | OK: `healthy` / `degraded` (dev/test) / `error` (producción sin config o fallo). Guard solo bloquea con `AppBackendStatus.error`. |
| Auth | OK: signIn/signOut/restore/refresh traducen a errores tipados; `refreshToken`/`expiresAt` nulos normalizados; logout siempre desautentica y limpia tenant. Se corrigió el auditor (permitía romper el flujo auténtico). |
| Session restore | OK (corregido): splash restaura, resuelve memberships/tenant y navega a ruta autorizada; nunca más queda en `/`. |
| Tenant context | OK: solo membresías válidas del usuario autenticado, membership inexistente/archivada → deny, A→B→A sin estado obsoleto, logout limpia, cambio de usuario limpia. |
| Settings V7 | OK: migración V7 no destructiva (`DROP NOT NULL setting_key`, `ADD updated_at`), unicidad por `organization_id` desde V3, sin `USING(true)`. |
| Remote store | OK: gateways Organización/Settings/Membership con mappers puros, filtros por tenant, errores tipados, selección por disponibilidad del cliente. |
| RLS | Verificación por contract tests SQL + revisión de migraciones V3–V7: `auth.uid()`, membresía activa, anti self-escalation, `super_admin` no asignable, `SECURITY DEFINER` con `search_path` explícito, sin bypass anon salvo feed público explícito. **No se ejecutó validación contra una instancia remota.** |
| Tests | **419 passed, 0 failed, 0 skipped** (8 tests nuevos de regresión) |
| Analyze | 0 errores, 0 warnings, 117 infos (ninguna en los archivos de las correcciones) |
| Web build | OK — `flutter build web --release` → `√ Built build\web` |
| Secrets | Ninguno: URL y anon key por `--dart-define` con placeholders; sin `service_role`. |
| Working tree | Solo las correcciones y los tests/del informe de la tarea (los artefactos generados `.dart_tool/**` y `.flutter-plugins-dependencies` se restauraron). |
| Hallazgos bloqueantes | Ninguno. |
| Hallazgos importantes | Pre-tenant audit entries se omiten (interim) hasta la normalización con tenant en 25.2B. |
| Pendientes 25.2B | Normalización de auditoría de auth con `organizationId`; puentear `watchAuthState` con `onAuthStateChange` de Supabase; validación con credenciales remotas reales. |
| **Decisión** | **GO PARA INTEGRACIÓN SB-025.2A** |

---

## 1. Hallazgo bloqueante corregido — bootstrap atascado en `/`

### Evidencia
Test sonda durante la auditoría:
```
PROBE path after pumps => /
Expected: not '/'  (FAIL)
```
Tras `restoreSession()` el router quedaba en `/` (SplashPage) sin navegación:
un usuario sin sesión o con sesión restaurada nunca salía del splash.

### Corrección (`lib/features/splash/presentation/pages/splash_page.dart`)
Tras restaurar, la página:
- **autenticado:** `loadMemberships(user.id)` (resuelve el tenant) y navega a
  `/inicio` (los guards redireccionan a `organizationAccessRequired`,
  `organizationArchived` o `organizationDenied` según el contexto);
- **no autenticado:** navega a `/login`;
- **error con `sessionExpired`:** navega a `/session-expired` (página
  recuperable);
- **otros errores:** navega a `/login`;
- protege contra navegación posterior a `dispose` (`if (!mounted) return;`) y
  aísla errores de resolución de membresías (el guard decide).

Reutiliza la arquitectura existente: `loadMemberships`/resolución de tenant del
`ActiveOrganizationController` y los guards de `auth_redirect.dart`. No duplica
lógica de autorización.

### Tests de regresión (`test/features/splash/presentation/splash_page_test.dart`)
| Caso | Assert |
| --- | --- |
| Sesión ausente | navega a `/login` |
| Sesión válida | restaura, resuelve `org-a` y navega a `/inicio` |
| Sesión expirada | navega a `/session-expired` |
| Memberships vacías | redirige a `/organization-access-required` |
| Error de restauración | navega a `/login` (no se queda en `/`) |
| Cambio de usuario | limpia el tenant previo y redirige |

---

## 2. Hallazgo — identidad obsoleta en `SupabaseAuthDatasource`

`_toSession` usaba `_currentUser ??= AuthUser(...)`: un `signIn` de otro
usuario sin `signOut` previo conservaba la identidad y el tenant anteriores.

**Corrección:** `_currentUser = AuthUser(...)` en cada sesión resuelta (el dato
remoto es la fuente de verdad).

**Test de regresión:** `signIn de otro usuario reemplaza la identidad previa`
en `test/features/authentication/data/supabase_auth_datasource_test.dart`.

---

## 3. Hallazgo — limpieza de tenant en cambio de usuario (`app.dart`)

El listener de `authControllerProvider` solo limpiaba el tenant en
`unauthenticated`/`error`. Un cambio de usuario autenticado (A→B) conservaba el
tenant de A.

**Corrección:** se limpia el tenant cuando cambia `user.id` entre estados
(comparando identidad, no el estado inmediato previo, ya que el cambio pasa por
`authenticating`). Durante refresh del mismo usuario NO se limpia
(requisito respetado).

**Cobertura:** caso "cambio de usuario" en `splash_page_test.dart`; el logout
ya estaba cubierto por `active_organization_logout_test.dart`.

---

## 4. Hallazgo — auditoría de acceso rompía signIn/restean en producción

`AuthAccessAuditor._record` construía `AuditEntry` con `organizationId: ''`
síncronamente dentro del `try` del controlador. `AuditEntry` lanza
`InvalidOrganizationId` en el constructor → cualquier `signIn` o
`restoreSession` exitoso terminaba en `AuthFailureType.unknown`
(`restoreSession` → `unauthenticated` + `sessionUnavailable`). Los tests del
sprint lo ocultaban sobrescribiendo el auditor.

**Corrección mínima (`auth_access_auditor.dart`):** los eventos sin
`organizationId`/`userId` asignables (previos a la resolución del tenant) se
omiten en vez de lanzar; cualquier error de registro se degrada (never rompe el
flujo de autenticación). La normalización completa (atribución a tenant) queda
registrada como pendiente 25.2B.

---

## 5. Verificaciones del quality gate (comandos reales)

| Comando | Resultado |
| --- | --- |
| `flutter pub get` | OK (regenera `.dart_tool` con supabase; se restauró al final) |
| `dart format lib test` | OK (2 archivos ajustados, uno de ellos `configuration_error_page.dart`: solo fin de línea) |
| `flutter analyze` | 0 errores, 0 warnings, 117 infos (baseline 116; ninguna en archivos corregidos) |
| `flutter test --reporter expanded` | **419 passed, 0 failed, 0 skipped** |
| `flutter build web --release` | **OK** (`√ Built build\web`) |
| `git diff --check` | Limpio (solo avisos LF/CRLF de artefactos restaurados) |
| `git status` | Solo correcciones + tests + informe |

### Limitaciones de validación remota
- No existe configuración de backend (URL/anon key) en el entorno; la
  validación de RLS y migraciones es por contract tests SQL
  (`multi_tenant_*_contract_test.dart`) y revisión estática de migraciones, no
  contra una instancia Supabase real. Se requiere para SB-025.2B.
- RLS remoto verificado: **no** (verificación basada en contract tests y
  revisión de código; la ejecución contra instancia real queda pendiente).

---

## 6. Cierre

- Restauración de artefactos generados: `git restore .dart_tool
  .flutter-plugins-dependencies` (only generated; se preservaron los cambios de
  la tarea).
- Commit de cierre: `fix: close SB-025.2A audit findings` (correcciones + tests
  + inversión del documento formal: vea
  `docs/architecture/SB025_SUPABASE_AUTH_ARCHITECTURE.md`, reporte de sprint
  `docs/reports/SB-025_2A_SUPABASE_AUTH_REPORT.md` y `docs/DECISION_LOG.md`
  DL-063).
- Sin push, sin merge, sin cambios en `main`.

---

## GO PARA INTEGRACIÓN SB-025.2A