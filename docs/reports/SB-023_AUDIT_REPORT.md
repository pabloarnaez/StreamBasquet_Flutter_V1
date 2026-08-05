# Auditoría independiente SB-023 — Multi-tenant Organizations

## Alcance y evidencia

### Estado SB-023.1

Evidencia final local: 304 tests aprobados (25 nuevos sobre la base de 279), 0 skipped, analyze con 0 errores/0 warnings/72 infos y format/diff sin cambios pendientes de calidad.

Los cinco bloqueantes del NO-GO quedaron cerrados en el Ã¡rbol local. Hay regresiones para rollback, idempotencia, aislamiento cross-tenant, guards, branding, auditorÃ­a y contratos RLS/FK. Estado preparado para re-auditorÃ­a; no integrado ni desplegado.

- Rama: `feature/sb-023-multi-tenant`.
- Base verificada: `ad673ec` es ancestro de HEAD.
- Commit funcional auditado: `1abf539`.
- Revisión directa de código, contratos, rutas, providers, mocks, tests y migración; no se tomó el reporte funcional como evidencia suficiente.

## Resultado ejecutivo

**NO-GO para integración.** El modelo y la UI demuestran una base multi-tenant, pero el aislamiento no está cerrado en las fronteras de datos ni en SQL. La suite verde prueba los casos implementados, no las invariantes completas declaradas por SB-023.

## Arquitectura

El dominio de `organizations` no importa Flutter, Riverpod ni Supabase; presentation consume repositorios/providers. `TenantContextService` y `ActiveOrganizationController` están separados de UI y los providers son overrideables.

Correcciones de auditoría: el dashboard y las rutas internas dejaron de ser públicas; el contexto valida que cada membership pertenezca al usuario autenticado; el controller invalida operaciones obsoletas y vacía el tenant visible durante un switch.

## Hallazgos bloqueantes

1. **Repositorios institucionales no son tenant-aware.** Los contratos y repositorios de Clubs, Categories, Teams, Persons, Players, Seasons, Rosters, RosterMemberships, Matches y Convocations mantienen `getAll()`/`getById(id)` globales. Los datasources Memory agregaron `getByOrganization`, pero los repositorios no lo usan. Las escrituras tampoco validan que el recurso y sus relaciones pertenezcan al tenant activo.
2. **Entidades críticas admiten tenant nulo o mutable.** `organizationId` sigue siendo opcional en múltiples entidades y varios `copyWith` aceptan reemplazarlo. Esto contradice la inmutabilidad del tenant y permite updates cross-tenant en Memory.
3. **Creación no atómica.** `TenantContextService.createOrganization` guarda organization y settings secuencialmente, sin rollback, membership `organizationAdmin` ni auditoría. Un fallo de settings deja una organización parcial.
4. **RLS no implementa autorización por rol ni tenant archivado.** Las policies nuevas usan solo `current_user_org_ids()`: cualquier miembro activo puede actualizar organization/settings. No existe check de `organizationAdmin`, bloqueo por status archivado ni protección específica contra autoescalada de memberships.
5. **FKs cross-tenant incompletas.** Faltan relaciones compuestas críticas para `permissions.role_id`, `memberships.role_id`, `seasons.competition_id`, `convocation_players`, `control_table_players`, `match_events`, `public_match_snapshots`, `sync_conflicts` y `remote_sync_sessions`.

## Hallazgos importantes

1. `Organization` y `OrganizationSettings` no validan IDs, timezone, locale o colores. `OrganizationSettings.modules` expone el Set recibido y no garantiza copia defensiva.
2. La migración crea unicidad sobre `organization_settings.organization_id`, incompatible con el modelo previo key/value que permite varias filas por organización; requiere migración de datos explícita.
3. `log_organization_created()` usa `SECURITY DEFINER SET search_path = public, auth`; `public` no es un search path endurecido. Debe usar `SET search_path = ''` y nombres totalmente calificados.
4. Módulos se muestran en settings, pero no existe guard de rutas ni supresión de providers por módulo. La UI no permite activarlos/desactivarlos realmente.
5. Branding se almacena, pero no existe ThemeExtension/aplicación tenant-aware ni validación de contraste; no se puede afirmar aislamiento visual A/B.
6. Auditoría funcional incompleta: faltan eventos de selección, fallo de switch, archive/restore, membership, settings, branding, módulos y denegación cross-tenant.
7. El test SQL original valida mayormente presencia textual; no prueba todas las FKs, roles, archived handling, autoescalada ni compatibilidad del schema.

## Hallazgos menores

- La API del repositorio Organization no incluye archive/restore/watch/slugExists con los nombres y semántica solicitados.
- Permanecen artefactos ignorados locales (`.dart_tool/`, `build/`, `flutter_01.log`); no están versionados.
- La documentación funcional sobredeclara “aislamiento” y “creación lógica agrupada”; debe condicionarse a resolver los bloqueantes.

## Tenant context y cache

La selección válida funciona para mocks A/B. La corrección de auditoría añade versionado de operaciones: logout o una selección posterior impide que un Future anterior vuelva a publicar estado. Durante el switch se elimina inmediatamente organization/settings/roles anteriores. Esto reduce stale cross-tenant en el controller, pero no compensa los repositorios globales ni aporta aislamiento a sus caches.

## SQL, FKs y policies

Inventario SB-023: dos enums, columnas de organizations/settings, índice único de slug, índice único de settings, índices `(organization_id,id)` generados, trigger de slug, trigger genérico de tenant inmutable, 23 FKs compuestas declaradas, dos policies nuevas y trigger de auditoría de creación.

Clasificación:

- Policies de lectura/escritura tenant por membership: **preliminares**.
- Autorización organizationAdmin/viewer: **incompleta**.
- Archived tenant: **incompleta**.
- Membership self-escalation: **incompleta**.
- Recursos públicos: **separados en migración anterior**, con `USING (true)` solo para lectura pública.
- Audit append-only: **preliminar**; insert tenant-aware, sin política de update/delete, pero falta validación de actor/rol en eventos SB-023.

## Seguridad

No se encontraron valores de secretos ni service-role en cliente. `access_token` y `refresh_token` aparecen como columnas preexistentes de schema; `password` aparece en contratos normales de autenticación. Los IDs `org-a/org-b` están limitados a mocks. Los bloqueantes de seguridad son las lecturas globales, escrituras sin validación cross-tenant y policies sin rol.

## Tests

La base reportaba 279 tests. Se agregaron regresiones para dashboard protegido, membership de otro usuario y limpieza visible durante switch. Resultado final: **280/280**, 0 skipped. `flutter analyze`: 0 errores, 0 warnings y 47 infos de lint informadas.

## Deuda y riesgo SB-024

No debe iniciarse SB-024 sobre repositorios globales: un dashboard agregador amplificaría la fuga cross-tenant. Antes de integrar deben cambiarse los contratos/repositories, endurecer entidades y creación atómica, completar FKs/RLS y ampliar los tests de contrato/ejecución. La validación contra Supabase remoto continúa pendiente después de corregir el SQL local.
