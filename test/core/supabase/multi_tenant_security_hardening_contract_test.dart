import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late String sql;

  setUpAll(() {
    final migrations = [
      File('supabase/migrations/20260803000003_multi_tenant_hardening.sql'),
      File(
        'supabase/migrations/20260804000004_multi_tenant_security_hardening.sql',
      ),
    ];
    for (final migration in migrations) {
      expect(migration.existsSync(), isTrue);
    }
    sql =
        migrations
            .map((file) => file.readAsStringSync())
            .join('\n')
            .toLowerCase();
  });

  test('RLS exige membresÃ­a activa y tenant activo', () {
    expect(sql, contains('auth.has_active_membership'));
    expect(sql, contains("o.status = 'active'"));
    expect(sql, contains('o.deleted_at is null'));
    expect(sql, contains('force row level security'));
  });

  test('viewer queda read-only y organization admin puede escribir', () {
    expect(sql, isNot(contains("'viewer' = any(m.role_codes)")));
    expect(sql, contains("'organization_admin' = any(m.role_codes)"));
    expect(sql, contains('for select to authenticated'));
    expect(sql, contains('auth.can_tenant_operation'));
  });

  test(
    'bloquea autoescalada, super admin tenant y escritura de auditorÃ­a',
    () {
      expect(sql, contains('user_id is distinct from auth.uid()'));
      expect(sql, contains("not ('super_admin' = any(role_codes))"));
      expect(
        sql,
        contains('revoke insert, update, delete on public.audit_logs'),
      );
    },
  );

  test('no deja policies institucionales de escritura abiertas', () {
    expect(
      RegExp(
        r'for\s+(insert|update|delete)[\s\s]*?using\s*\(\s*true\s*\)',
      ).hasMatch(sql),
      isFalse,
    );
    expect(
      RegExp(
        r'for\s+insert[\s\s]*?with\s+check\s*\(\s*true\s*\)',
      ).hasMatch(sql),
      isFalse,
    );
  });

  test('FKs crÃ­ticas usan organization_id en padre e hijo', () {
    for (final constraint in [
      'matches_org_home_team_fkey',
      'matches_org_away_team_fkey',
      'convocations_org_roster_fkey',
      'convocation_players_org_convocation_fkey',
      'convocation_players_org_player_fkey',
      'control_players_org_session_fkey',
      'control_players_org_player_fkey',
      'match_events_org_session_fkey',
      'match_events_org_match_fkey',
      'public_snapshots_org_match_fkey',
      'public_events_org_match_fkey',
      'remote_sessions_org_match_fkey',
      'sync_outbox_org_match_fkey',
      'sync_conflicts_org_match_fkey',
    ]) {
      expect(sql, contains(constraint), reason: 'Falta $constraint');
    }
    expect(sql, contains('foreign key (organization_id, match_id)'));
    expect(sql, contains('references public.matches(organization_id, id)'));
  });

  test('tenant archivado no puede escribir', () {
    expect(sql, contains("o.status = 'active'"));
    expect(
      sql,
      contains('select auth.has_active_membership(target_org) and exists'),
    );
  });
}
