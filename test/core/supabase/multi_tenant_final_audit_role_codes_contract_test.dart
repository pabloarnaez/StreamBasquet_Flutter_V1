import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Tests de contrato de la migración V6 (SB-023 final audit).
///
/// Verifica que el RPC `provision_organization` crea la membresía del
/// administrador con `role_codes = ARRAY['organization_admin']`, de modo que
/// `auth.can_tenant_operation` autorice las escrituras del tenant y el
/// administrador provisionado no quede bloqueado.
void main() {
  late String sql;

  setUpAll(() {
    final migration = File(
      'supabase/migrations/20260808000006_sb023_final_audit_role_codes.sql',
    );
    expect(migration.existsSync(), isTrue);
    sql = migration.readAsStringSync().toLowerCase();
  });

  test('redefine el RPC provision_organization con search_path seguro', () {
    expect(sql, contains('provision_organization'));
    expect(sql, contains('security definer'));
    expect(sql, contains('set search_path = public, pg_temp'));
    expect(sql, contains('auth.uid()'));
  });

  test('asigna role_codes organization_admin a la membresía provisionada', () {
    expect(
      sql,
      contains("role_codes = array['organization_admin']"),
      reason: 'El administrador provisionado debe poder escribir en el tenant',
    );
  });

  test('crea solo organization_admin, nunca super_admin', () {
    expect(sql, contains("'organization_admin'"));
    expect(sql, isNot(contains("'super_admin'")));
  });

  test('mantiene la firma y los grants de la función', () {
    expect(sql, contains('requested_name text'));
    expect(
      sql,
      contains(
        'revoke all on function public.provision_organization(text,text,text,text,uuid)',
      ),
    );
    expect(
      sql,
      contains('grant execute on function public.provision_organization'),
    );
  });
}
