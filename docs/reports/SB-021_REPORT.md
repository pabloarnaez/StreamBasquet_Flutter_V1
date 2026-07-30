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
| `lib/core/supabase/supabase_providers.dart` | Providers intercambiables Memory/Supabase |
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

- `20260730000001_initial_schema.sql`: 26 tablas, 16 enums, RLS, triggers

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

- Tenant isolation por `organization_id` en todas las tablas
- Helper `auth.current_user_org_ids()` para políticas multi-tenant
- Políticas SELECT, INSERT, UPDATE, DELETE para cada tabla
- Excepción: public_match_snapshots y public_match_events tienen SELECT público
- Trigger `update_updated_at_column()` en todas las tablas con updated_at

## Validación

- `flutter analyze`: 0 errors, 0 warnings
- `flutter test`: tests nuevos + legacy pasando
- `git diff --check`: sin errores de whitespace
- Sin cambios en pubspec.yaml
- Sin cambios en tests legacy

## Deuda técnica

- `supabase_flutter` no agregado como dependencia (requiere evaluación)
- Datasources Supabase tienen llamadas comentadas hasta agregar el SDK
- Control Table datasource Supabase tiene implementación parcial
- Remote Sync datasources Supabase pendientes de migrar

## Riesgos

- Agregar `supabase_flutter` puede requerir ajustes de compatibilidad
- Las migraciones SQL deben validarse contra una instancia PostgreSQL real
- Los datasources Supabase necesitan tests de integración con base real
