# SB-021 Report — Persistence & Backend

## Resumen

Se implementó la infraestructura de persistencia preparada para producción
usando Supabase como backend objetivo. Se crearon migraciones SQL versionadas
para 26 tablas con RLS multi-tenant, se implementaron datasources Supabase
intercambiables con los existentes Memory, y se agregó el módulo de auditoría
centralizada.

## Archivos creados

| Archivo | Propósito |
|---------|-----------|
| `supabase/migrations/20260730000001_initial_schema.sql` | Migration V1: schema completo |
| `lib/core/supabase/supabase_client.dart` | Inicialización del cliente Supabase |
| `lib/core/supabase/supabase_config.dart` | Configuración por entorno |
| `lib/core/supabase/supabase_datasource_helper.dart` | Helper base CRUD para datasources |
| `lib/core/supabase/supabase_datasources.dart` | Barrel de datasources |
| `.env.example` | Variables de entorno |
| `lib/features/audit/domain/entities/audit_entry.dart` | Entidad de auditoría |
| `lib/features/audit/domain/repositories/audit_repository.dart` | Repositorio abstracto de auditoría |
| `lib/features/audit/audit.dart` | Barrel de auditoría |
| `lib/features/audit/domain/domain.dart` | Barrel de dominio de auditoría |
| `lib/features/audit/data/data.dart` | Barrel de data de auditoría |
| `lib/features/audit/data/datasources/memory/memory_audit_datasource.dart` | Datasource Memory de auditoría |
| `lib/features/audit/data/datasources/supabase/supabase_audit_datasource.dart` | Datasource Supabase de auditoría |
| `lib/features/audit/data/repositories/supabase/supabase_audit_repository.dart` | Repositorio Supabase de auditoría |
| `lib/features/clubs/data/datasources/supabase/supabase_club_datasource.dart` | Datasource Supabase de clubs |
| `lib/features/clubs/data/datasources/supabase/supabase_category_datasource.dart` | Datasource Supabase de categorías |
| `lib/features/clubs/data/datasources/supabase/supabase_team_datasource.dart` | Datasource Supabase de equipos |
| `lib/features/clubs/data/repositories/supabase/supabase_club_repository.dart` | Repositorio Supabase de clubs |
| `lib/features/clubs/data/repositories/supabase/supabase_category_repository.dart` | Repositorio Supabase de categorías |
| `lib/features/clubs/data/repositories/supabase/supabase_team_repository.dart` | Repositorio Supabase de equipos |
| `lib/features/players/data/datasources/supabase/supabase_person_datasource.dart` | Datasource Supabase de personas |
| `lib/features/players/data/datasources/supabase/supabase_player_datasource.dart` | Datasource Supabase de jugadores |
| `lib/features/tournaments/data/datasources/supabase/supabase_season_datasource.dart` | Datasource Supabase de temporadas |
| `lib/features/tournaments/data/datasources/supabase/supabase_roster_datasource.dart` | Datasource Supabase de planteles |
| `lib/features/tournaments/data/datasources/supabase/supabase_roster_membership_datasource.dart` | Datasource Supabase de membresías |
| `lib/features/matches/data/datasources/supabase/supabase_match_datasource.dart` | Datasource Supabase de partidos |
| `lib/features/convocations/data/datasources/supabase/supabase_convocation_datasource.dart` | Datasource Supabase de convocatorias |
| `lib/features/control_table/data/datasources/supabase/supabase_control_table_datasource.dart` | Datasource Supabase de mesa de control |
| `test/core/supabase/supabase_config_test.dart` | Tests de configuración |
| `test/features/audit/domain/audit_entry_test.dart` | Tests de entidad AuditEntry |
| `test/features/audit/data/memory_audit_datasource_test.dart` | Tests de MemoryAuditDatasource |
| `docs/architecture/SB021_BACKEND_ARCHITECTURE.md` | Documento de arquitectura backend |

## Migraciones creadas

- `20260730000001_initial_schema.sql`: 26 tablas, 21 enums, RLS, triggers `update_updated_at`

## Tablas creadas

organizations, organization_settings, roles, permissions, memberships,
clubs, categories, teams, persons, players, competitions, seasons,
rosters, roster_memberships, matches, convocations, convocation_players,
control_table_sessions, control_table_players, match_events,
public_match_snapshots, public_match_events, sync_outbox, sync_conflicts,
remote_sync_sessions, audit_logs

## Repositories implementados (Supabase)

- ClubRepository, CategoryRepository, TeamRepository
- AuditRepository

## Datasources implementados (Supabase)

- Club, Category, Team, Person, Player, Season, Roster, RosterMembership
- Match, Convocation, ControlTableSession, Audit

## RLS implementado

- Tenant isolation por `organization_id` en todas las tablas institucionales
  (26 tablas con RLS habilitada, incluyendo `remote_sync_sessions`)
- Helper `auth.current_user_org_ids()` con `SECURITY DEFINER` para políticas
  multi-tenant sin recursión de RLS sobre `memberships`
- Políticas SELECT, INSERT, UPDATE, DELETE por organization_id en 24 tablas
  (generadas en bloque DO) + políticas explícitas
- `audit_logs` es append-only: SOLO SELECT e INSERT por tenant, sin UPDATE/DELETE
- Excepciones:
  - `public_match_snapshots` y `public_match_events`: SELECT público
    `USING (true)` para live scores (escrituras siguen tenant-isoladas)
  - `organizations`: solo lectura por membresía (`org_isolation_select`);
    escritura y roles administrados quedan pendientes de SB-022/SB-023
- Trigger `update_updated_at_column()` en todas las tablas con updated_at

## Validación

- `flutter analyze`: 0 errors, 0 warnings, 40 infos (todas pre-existentes, estilo)
- `flutter test --enable-impeller`: 179/179 tests pasan, 0 skipped
  - 12 tests legacy de design_system
  - 51 tests legacy de control_table
  - 11 tests legacy de convocations
  - 7 tests legacy de live_match_events (SB-019)
  - 15 tests legacy de remote_sync (SB-020)
  - 6 tests nuevos de SupabaseConfig
  - 3 tests nuevos de AuditEntry
  - 3 tests nuevos de MemoryAuditDatasource
- `dart format`: 6 archivos formateados, sin errores
- `git diff --check`: sin errores de whitespace
- Sin cambios en pubspec.yaml
- Sin cambios en tests legacy
- Nota: `flutter test` requiere `--enable-impeller` en Flutter 3.44.x Windows
  por incompatibilidad del backend SkSL con shaders Vulkan de Material Design

## Dependencia Supabase (decisión)

**Opción A — sin dependencia**, aplicada:

- La arquitectura compila sin `supabase_flutter`
- Todos los contratos y adaptadores usan abstracciones propias
  (`SupabaseDatasourceHelper<T>`, `SupabaseClientProvider`)
- El SDK real se integrará en un sprint posterior cuando se requiera
  conexión productiva
- Memory datasource disponible como backend por defecto en tests y desarrollo

## Deuda técnica

- `supabase_flutter` no agregado como dependencia (Opción A, documentado)
- Datasources Supabase son scaffold con métodos placeholder
- Control Table datasource Supabase tiene implementación parcial
- Remote Sync datasources Supabase pendientes de migrar
- Escritura institucional (organizaciones, roles, membresías) requiere
  autenticación real y path privilegiado (SB-022/SB-023)
- Tests de integración con base PostgreSQL real no implementados
- FKs cross-tenant sin restricción compuesta (riesgo SB-023): p. ej. `teams.club_id`
  no valida que club y team pertenezcan a la misma organización

## Riesgos SB-022 (Auth)

- Las políticas RLS dependen de `auth.current_user_org_ids()` que requiere
  el helper SQL de Supabase Auth
- Sin Auth real, RLS no puede validarse
- La migración SQL asume UUIDs de Auth; cualquier cambio en el modelo de
  usuarios requerirá ajustes

## Riesgos SB-023 (Memberships)

- La tabla `memberships` es central para RLS pero no tiene seed data
- Las políticas RLS referencian `memberships` como fuente de verdad para
  pertenencia a organización
- Sin datos de membresía, RLS rechazará todas las consultas
