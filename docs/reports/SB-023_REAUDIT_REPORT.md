# Reauditoría independiente SB-023 / SB-023.1

Fecha: 2026-08-05
Rama: `feature/sb-023-multi-tenant`
Commits: `1abf539` (SB-023), `dde6da6` (auditoría anterior), `73a0bd2` (hardening)

## Resultado ejecutivo

**NO-GO para integración.** El commit de hardening está presente, es descendiente de la auditoría anterior y la suite local es estable, pero la inspección directa encontró los cinco bloqueantes todavía abiertos. Los tests verdes no ejercitan esas garantías reales.

## Evidencia Git y tooling

- Rama correcta y árbol limpio al iniciar la reauditoría.
- `73a0bd2` es ancestro de `HEAD`; no hubo merge ni modificación de `main`.
- `flutter pub get`: aprobado.
- `dart format .` y `dart format --set-exit-if-changed .`: 383 archivos, 0 cambios.
- `flutter analyze --no-pub`: 0 errores, 0 warnings, 72 infos.
- `flutter test --reporter expanded --no-pub`: 304/304 aprobados, 0 skipped, aproximadamente 39 segundos, sin timeout.
- La ejecución reproducible requiere salir del sandbox y suprimir telemetría debido al acceso denegado a `C:\Users\pablo\AppData\Roaming\.dart-tool\dart-flutter-telemetry-session.json`.

## Bloqueante 1 — repositories tenant-aware: ABIERTO

Los contratos de application fueron mejorados, pero varios repositories Memory consultan `dataSource.getById(id)` global y recién después comparan `organizationId`. También existen consultas globales especializadas que se filtran en repository (`getBySeason`, `getByTeam`, `getUpcoming`, `getByStatus`). Esto incumple el requisito de filtrar desde datasource y aumenta la superficie de fuga/cache accidental.

Evidencia: Clubs, Categories, Teams, Persons, Players, Seasons, Rosters, RosterMemberships, Matches y Convocations conservan datasources con `getAll()`/`getById(String id)`. `SupabaseDatasourceHelper` conserva `getAll({String? organizationId})`, `getById(String id)` y `query` con tenant opcional. Organization es una excepción legítima de catálogo accesible, y Role/Permission son catálogos de autorización, pero las entidades deportivas no lo son.

## Bloqueante 2 — organizationId obligatorio e inmutable: ABIERTO

`ControlTablePlayer` no contiene `organizationId`, pese a estar incluido explícitamente en el alcance. La mayoría de entidades usa sólo `assert(organizationId != '')`; los asserts desaparecen en release. Sus `fromJson` convierten ausencia de tenant en `''`, por lo que no existe validación runtime deny-by-default. La inmutabilidad de `copyWith` sí fue mejorada, pero obligatoriedad y validación no están cerradas.

## Bloqueante 3 — provisioning atómico: ABIERTO

`OrganizationProvisioningService` revierte Organization, Settings, Membership y Audit. Sin embargo, `OrganizationProvisioningStep.selection` es únicamente un hook ejecutado antes de retornar: el servicio no selecciona `ActiveOrganizationContext`. La selección real ocurre luego, en `ActiveOrganizationController.createOrganization`, fuera del `try/catch` y después de que el servicio ya confirmó sus snapshots.

Si la publicación del estado o `_reloadRoles` falla, los cuatro registros persisten y el contexto puede quedar parcialmente seleccionado. El test de “fallo en selection” sólo hace lanzar el hook; no prueba una selección real ni su restauración. Por lo tanto no existe una transacción lógica de cinco etapas.

El RPC SQL sí es transaccional por semántica PostgreSQL, usa `auth.uid()`, `SECURITY DEFINER`, search path fijo y EXECUTE restringido, pero no compensa el defecto Memory.

## Bloqueante 4 — RLS: ABIERTO

La matriz evita escrituras de viewer y limita coach/tableOfficial por tabla, valida membership/tenant activos y revoca escrituras directas de audit. No obstante:

- las policies genéricas de `roles` permiten a organizationAdmin actualizar o eliminar filas `is_system`; el comentario afirma protección, pero no existe policy que la aplique;
- membership insert/update bloquea `super_admin` sólo en `role_codes`, sin validar que `role_id` pertenezca al tenant y no sea un rol de sistema/plataforma;
- la migración V3 conserva `log_organization_created()` con `SECURITY DEFINER SET search_path = public, auth`, superficie que V4 no reemplaza;
- `organization_settings_org_unique_idx` se crea sin migrar el modelo key/value preexistente a una fila por tenant, por lo que puede fallar sobre datos remotos existentes;
- la cobertura RLS es textual; no se ejecuta una base local con identidades/roles reales.

No se observó `USING (true)` de escritura institucional en V4, pero las brechas anteriores impiden cerrar RLS.

## Bloqueante 5 — FKs cross-tenant: ABIERTO

Las constraints compuestas críticas están declaradas y el orden de columnas es correcto. Sin embargo, no hay índices child compuestos compatibles para todas las relaciones: por ejemplo Matches/Season/HomeTeam/AwayTeam, Teams/Club/Category, Players/Person, Rosters/Team/Season y Convocations/Match/Team/Roster. Los índices genéricos sólo por `organization_id` no sustituyen los índices `(organization_id, foreign_id)` requeridos para checks y joins.

Además, el contrato actual concatena V3+V4 y verifica presencia de nombres; no valida duplicados, orden de aplicación ni ejecución real. La unicidad parent está ampliamente cubierta, pero el requisito completo de constraints más índices no se cumple.

## Hallazgos importantes

- Organization tiene validator de aplicación y Settings copia defensivamente módulos.
- Guards de rutas y un provider están probados, pero no hay cobertura explícita de todos los módulos solicitados; `audit` no tiene mapping de ruta.
- Branding A/B/A y logout tienen tests, pero el contraste usa selección blanco/negro, no un cálculo/umbral WCAG con fallback verificable.
- El catálogo declara 16 audit events, pero 12 aparecen sólo en el test del catálogo. No hay integración operativa para update/archive/restore, lifecycle de membership, settings, branding, módulos ni denegaciones cross-tenant reales.
- La documentación anterior sobredeclara “cinco bloqueantes cerrados”; este reporte la reemplaza como evidencia vigente.

## Tests críticos

Hay cobertura útil para repositories, rollback de cuatro colecciones, idempotencia, guards, branding y contratos SQL. Faltan pruebas reales para selección atómica, validación runtime de tenant en release-equivalent paths, policies sobre roles de sistema, migración de settings existente e índices de todas las FKs. `crossTenantAccessDenied` se prueba invocando el servicio directamente, no desde una denegación real.

## Deuda y readiness SB-024

La validación remota de Supabase sigue pendiente, pero ya no puede clasificarse como única deuda: existen defectos locales demostrables. SB-024 no está autorizado y no debe comenzar sobre este estado.

## Decisión

Los bloqueantes 1, 2, 3, 4 y 5 permanecen **ABIERTOS** según el criterio estricto solicitado. Se requiere un commit de corrección separado y una nueva reauditoría completa antes de integrar.

## Actualización SB-023.2C (2026-08-05)

Commit `fix: harden SB-023 tenant RLS and cross-tenant constraints` (pendiente de validación e integración). Cierra parcialmente el bloqueante 4 y completa el bloqueante 5:

- **Bloqueante 4 (RLS) — avance:** `roles` ya no permite insertar/editar/eliminar filas `is_system` (`roles_manage_non_system_*`); `memberships` exige que `role_id` exista en el mismo tenant (`roles` por `(id, organization_id)`) además de bloquear `super_admin` y la autoescalada; `log_organization_created()` se redefine con `search_path = public, pg_temp`. **Sigue abierto:** migración de settings key/value a una fila por tenant y ejecución RLS contra base real (la cobertura sigue siendo textual).
- **Bloqueante 5 (FKs cross-tenant) — cerrado en migración:** se agregan los índices compuestos `(organization_id, foreign_id)` para todas las relaciones (Matches/Season/Home/Away, Teams/Club/Category, Players/Person, Rosters/Team/Season, Convocations/Match/Team/Roster, etc.), con `organization_id` siempre a la izquierda. La verificación sigue siendo estructural (tests de contrato), no ejecución real.
