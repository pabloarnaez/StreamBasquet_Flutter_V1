import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Tests de contrato de la migración multi-tenant V3 (SB-023).
///
/// Verifican invariantes estructurales del archivo SQL sin ejecutar una base
/// de datos: unicidad compuesta, inmutabilidad del tenant, protección de slug,
/// settings por organización y ausencia de `USING(true)` en escritura.
void main() {
  final migration = File(
    'supabase/migrations/20260803000003_multi_tenant_hardening.sql',
  );
  late String sql;

  setUpAll(() {
    expect(
      migration.existsSync(),
      isTrue,
      reason: 'La migración V3 debe existir',
    );
    sql = migration.readAsStringSync();
  });

  test('existe y declara enums de organizations', () {
    expect(sql, contains('organization_status'));
    expect(sql, contains('subscription_plan'));
  });

  test('endurece organizations con slug único case-insensitive', () {
    expect(sql, contains('organizations_slug_unique_idx'));
    expect(sql, contains('lower(slug)'));
  });

  test('agrega trigger de slug válido', () {
    expect(sql, contains('enforce_valid_organization_slug'));
    expect(sql, contains('enforce_valid_organization_slug_trigger'));
  });

  test('settings únicos por organización', () {
    expect(sql, contains('organization_settings_org_unique_idx'));
  });

  test('agrega unicidad compuesta (organization_id, id) en entidades', () {
    // Los nombres de índice se generan dinámicamente en el DO block; se
    // valida el patrón y la lista de tablas cubiertas.
    expect(sql, contains("'uq_' || t || '_org_id'"));
    expect(sql, contains('CREATE UNIQUE INDEX IF NOT EXISTS'));
    expect(sql, contains('(organization_id, id)'));
    for (final table in [
      'clubs',
      'teams',
      'players',
      'seasons',
      'rosters',
      'roster_memberships',
      'matches',
      'convocations',
      'sync_outbox',
      'sync_conflicts',
    ]) {
      expect(
        sql,
        contains("'$table'"),
        reason: 'La tabla $table debe estar en la lista de hardening',
      );
    }
  });

  test('bloquea migración de tenant con trigger inmutable', () {
    expect(sql, contains('enforce_organization_id_immutable'));
    expect(
      sql,
      contains('organization_id es inmutable'),
      reason: 'Debe documentar el mensaje anti-migración',
    );
  });

  test('agrega política de escritura de settings por tenant', () {
    expect(sql, contains('organization_settings_manage'));
  });

  test('agrega auditoría de creación de organización', () {
    expect(sql, contains('log_organization_created'));
    expect(sql, contains('organization.created'));
  });

  test('no usa USING(true) en políticas de escritura', () {
    final insertWithCheck = RegExp(
      r'FOR\s+INSERT\s+WITH\s+CHECK\s*\(\s*true\s*\)',
      caseSensitive: false,
    );
    final updateUsing = RegExp(
      r'FOR\s+UPDATE\s+USING\s*\(\s*true\s*\)',
      caseSensitive: false,
    );
    expect(insertWithCheck.hasMatch(sql), isFalse);
    expect(updateUsing.hasMatch(sql), isFalse);
  });

  test('es incremental y no destructiva', () {
    expect(sql, contains('ADD COLUMN IF NOT EXISTS'));
    expect(sql.contains('DROP TABLE'), isFalse);
    expect(sql.contains('TRUNCATE'), isFalse);
  });
}
