import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/authorization/domain/entities/role.dart';

void main() {
  group('Role.copyWith (tenant inmutabilidad)', () {
    test('copyWith no permite transferir el tenant', () {
      const original = Role(
        id: 'r1',
        code: 'org_admin',
        name: 'Admin',
        organizationId: 'org-a',
      );
      final updated = original.copyWith(description: 'Editado');
      expect(updated.organizationId, 'org-a');
    });

    test('los demás campos sí se actualizan', () {
      const original = Role(
        id: 'r1',
        code: 'org_admin',
        name: 'Admin',
        organizationId: 'org-a',
      );
      final updated = original.copyWith(name: 'Administrador');
      expect(updated.name, 'Administrador');
      expect(updated.organizationId, 'org-a');
    });
  });
}
