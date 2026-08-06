import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Tests de contrato de la migración V5 (SB-023.2C).
///
/// Verifican invariantes estructurales del archivo SQL sin ejecutar una base:
/// protección de roles de sistema, validación intra-tenant de role_id en
/// membresías, search_path restringido en SECURITY DEFINER legacy e índices
/// compuestos cross-tenant para todas las FKs.
void main() {
  late String sql;

  setUpAll(() {
    final migration = File(
      'supabase/migrations/20260805000005_sb023_2c_rls_cross_tenant_hardening.sql',
    );
    expect(
      migration.existsSync(),
      isTrue,
      reason: 'La migración V5 debe existir',
    );
    sql = migration.readAsStringSync().toLowerCase();
  });

  test('protege roles de sistema: sin insert/update/delete de is_system', () {
    expect(sql, contains('roles_manage_non_system_insert'));
    expect(sql, contains('roles_manage_non_system_update'));
    expect(sql, contains('roles_manage_non_system_delete'));
    expect(sql, contains('and not new.is_system'));
    expect(sql, contains('and not is_system'));
  });

  test('memberships valida rol dentro del tenant y bloquea auto-escalada', () {
    expect(sql, contains('user_id is distinct from auth.uid()'));
    expect(
      sql,
      contains('r.id = role_id and r.organization_id = organization_id'),
      reason: 'Debe exigir que role_id pertenezca al mismo tenant',
    );
    expect(sql, contains("not ('super_admin' = any(role_codes))"));
  });

  test('memberships no permite otorgarse a uno mismo una membresía', () {
    expect(
      sql,
      contains('auth.uid() is distinct from user_id'),
      reason: 'Debe impedir autoasignación al momento de insertar',
    );
  });

  test('endurece search_path de la función de auditoría legacy', () {
    expect(sql, contains('log_organization_created'));
    expect(
      sql,
      contains('set search_path = public, pg_temp'),
      reason: 'Debe reemplazar el search_path amplio public, auth',
    );
  });

  test('agrega índices compuestos para cada FK cross-tenant', () {
    for (final index in [
      'idx_categories_org_club',
      'idx_teams_org_club',
      'idx_teams_org_category',
      'idx_players_org_person',
      'idx_players_org_team',
      'idx_rosters_org_team',
      'idx_rosters_org_season',
      'idx_roster_memberships_org_roster',
      'idx_roster_memberships_org_player',
      'idx_matches_org_season',
      'idx_matches_org_home_team',
      'idx_matches_org_away_team',
      'idx_convocations_org_match',
      'idx_convocations_org_roster',
      'idx_convocations_org_team',
      'idx_control_sessions_org_match',
      'idx_public_events_org_match',
      'idx_sync_outbox_org_match',
    ]) {
      expect(sql, contains(index), reason: 'Falta el índice $index');
      expect(
        sql.contains('(organization_id, '),
        isTrue,
        reason: 'Todo índice compuesto debe liderar con organization_id',
      );
    }
  });

  test('es incremental y no destructiva', () {
    expect(sql.contains('drop table'), isFalse);
    expect(sql.contains('truncate table'), isFalse);
    final openPolicy = RegExp(
      r'for\s+(insert|update|delete)[\s\s]*?using\s*\(\s*true\s*\)',
    );
    final openCheck = RegExp(
      r'for\s+insert[\s\s]*?with\s+check\s*\(\s*true\s*\)',
    );
    expect(openPolicy.hasMatch(sql), isFalse);
    expect(openCheck.hasMatch(sql), isFalse);
  });
}
