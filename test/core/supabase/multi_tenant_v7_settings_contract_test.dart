import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Tests de contrato de la migración V7 (SB-025.2A).
///
/// La migración canoniza la fila única de `organization_settings` por tenant:
/// deja de exigir la columna legacy key/value (V1) y agrega `updated_at`.
/// No altera RLS ni borra datos existentes.
void main() {
  late String sql;

  setUpAll(() {
    final migration = File(
      'supabase/migrations/20260910000001_sb025_2a_settings_canonical.sql',
    );
    expect(migration.existsSync(), isTrue);
    sql = migration.readAsStringSync().toLowerCase();
  });

  test('incremental y no destructivo: no usa USING(true)', () {
    expect(sql, isNot(contains('using (true)')));
    expect(sql, isNot(contains('drop table')));
    expect(sql, isNot(contains('set row security')));
  });

  test('setting_key deja de ser NOT NULL para la fila canónica', () {
    expect(sql, contains('setting_key'));
    expect(sql, contains('alter column setting_key drop not null'));
  });

  test('agrega updated_at de forma idempotente', () {
    expect(sql, contains('add column if not exists updated_at timestamptz'));
  });

  test('mantiene la columna legacy documentada', () {
    expect(sql, contains('comment on column public.organization_settings'));
  });
}
