# SB-021 — Backend Architecture

## Overview

SB-021 establishes the persistence infrastructure for Stream Básquet using
Supabase as the backend platform. This document describes the architecture
decisions, schema structure, and datasource strategy.

## Technology Stack

| Layer | Technology | Status |
|-------|-----------|--------|
| Database | PostgreSQL 15+ | Schema defined |
| API | Supabase PostgREST | Prepared |
| Auth | Supabase Auth | Prepared |
| RLS | Row Level Security | Implemented |
| Realtime | Supabase Realtime | Prepared |
| Storage | Supabase Storage | Prepared |
| Edge Functions | Deno (Supabase) | Prepared |

## Architecture Principles

1. **Domain-independent**: All domain entities remain Dart-only with no
   Supabase dependency.
2. **Repository pattern**: Domain defines interfaces; data layer implements
   them. Implementations are swappable.
3. **Memory for tests**: Existing MemoryDatasource implementations are
   preserved and used in tests.
4. **Supabase for production**: SupabaseDatasource implementations use the
   same interfaces and are activated when credentials are configured.
5. **SQL as truth**: `supabase/migrations/` contains the authoritative schema.

## Schema Organization

All 26 tables are organized in a single migration:

```
supabase/migrations/
  └── 20260730000001_initial_schema.sql
```

### Table Groups

| Group | Tables | Tenant Isolation |
|-------|--------|-----------------|
| Organizations | organizations, organization_settings, roles, permissions | Organization-level |
| Users & Auth | memberships | User → Organization |
| Clubs | clubs, categories | organization_id |
| Teams | teams | organization_id |
| Persons & Players | persons, players | organization_id |
| Seasons | competitions, seasons | organization_id |
| Rosters | rosters, roster_memberships | organization_id |
| Matches | matches | organization_id |
| Convocations | convocations, convocation_players | organization_id |
| Control Table | control_table_sessions, control_table_players | organization_id |
| Live Events | match_events, public_match_snapshots, public_match_events | organization_id |
| Sync | sync_outbox, sync_conflicts, remote_sync_sessions | organization_id |
| Audit | audit_logs | organization_id |

## Row Level Security

Every tenant-isolated table has RLS policies for SELECT, INSERT, UPDATE, DELETE
based on `organization_id`. A helper function `auth.current_user_org_ids()`
returns the organizations the authenticated user belongs to. The helper is
`SECURITY DEFINER` with a fixed `search_path` to avoid RLS recursion on
`memberships`.

Public match data (snapshots and events) has unrestricted SELECT access for
live score viewing; writes remain tenant-isolated.

`audit_logs` is append-only: SELECT and INSERT for the tenant, no UPDATE/DELETE
from clients.

Institutional writes (organizations, roles, memberships) are intentionally not
granted to authenticated clients until SB-022/SB-023 provides real Auth and
role checks. They must go through a privileged path (migrations or a server-side
service role).

## Datasource Strategy

### Current state (development/testing)
```
Feature
  └── MemoryDatasource  ← in-memory, no persistence
```

### Target state (production)
```
Feature
  ├── MemoryDatasource  ← tests only
  └── SupabaseDatasource ← production via Repository
```

### Switching mechanism
Providers check `SupabaseClientProvider.isAvailable` and return the
appropriate datasource implementation.

## Migration Strategy

1. Initial schema: single migration with all tables, enums, RLS, triggers
2. Future migrations: incremental, versioned by timestamp
3. Idempotent: `CREATE IF NOT EXISTS` patterns used where applicable

## Environment Configuration

| Variable | Description | Required |
|----------|-------------|----------|
| SUPABASE_URL | Supabase project URL | Yes |
| SUPABASE_ANON_KEY | Anonymous API key | Yes |
| APP_ENV | development / production | No |

> **Seguridad:** la service role key NO se expone al cliente móvil. Solo se
> usa en server-side (edge functions / migrations) para writes institucionales
> pendientes de SB-022/SB-023.

## ER Model

```
organizations
  ├── organization_settings
  ├── roles → permissions
  ├── memberships (user_id)
  ├── clubs
  │   └── categories
  ├── teams
  ├── persons → players
  ├── competitions → seasons
  ├── rosters → roster_memberships
  ├── matches
  │   ├── convocations → convocation_players
  │   ├── control_table_sessions → control_table_players
  │   └── public_match_snapshots → public_match_events
  ├── match_events
  ├── sync_outbox
  ├── sync_conflicts → remote_sync_sessions
  └── audit_logs
```
