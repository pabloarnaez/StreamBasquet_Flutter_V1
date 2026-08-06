import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/core/errors/tenant_exception.dart';
import 'package:stream_basquet/features/tournaments/domain/entities/competition.dart';
import 'package:stream_basquet/features/tournaments/domain/entities/tournament.dart';

void main() {
  group('Competition (tenant-aware)', () {
    test('organizationId es obligatorio y no vacío', () {
      expect(
        () => Competition(id: 'c1', organizationId: '', name: 'Liga'),
        throwsA(isA<InvalidOrganizationId>()),
      );
      final c = Competition(id: 'c1', organizationId: 'org-a', name: 'Liga');
      expect(c.organizationId, 'org-a');
    });

    test('fromJson falla si falta el tenant (deny-by-default)', () {
      expect(
        () => Competition.fromJson(const {'id': 'c1', 'name': 'Liga'}),
        throwsA(isA<TenantContextRequired>()),
      );
      final c = Competition.fromJson(const {
        'id': 'c1',
        'organizationId': 'org-a',
        'name': 'Liga',
      });
      expect(c.toJson()['organizationId'], 'org-a');
    });

    test('organizationId integrado en equality y JSON', () {
      final a = Competition(id: 'c1', organizationId: 'org-a', name: 'Liga');
      final b = Competition(id: 'c1', organizationId: 'org-b', name: 'Liga');
      expect(a == b, isFalse);
    });
  });

  group('Tournament (tenant-aware)', () {
    test('organizationId obligatorio y no vacío', () {
      expect(
        () => Tournament(id: 't1', organizationId: '  ', name: 'Torneo'),
        throwsA(isA<InvalidOrganizationId>()),
      );
    });

    test('fromJson exige tenant y toJson lo conserva', () {
      expect(
        () => Tournament.fromJson(const {'id': 't1', 'name': 'Torneo'}),
        throwsA(isA<TenantContextRequired>()),
      );
      final t = Tournament.fromJson(const {
        'id': 't1',
        'organizationId': 'org-a',
        'name': 'Torneo',
      });
      expect(t.organizationId, 'org-a');
      expect(t.toJson()['organizationId'], 'org-a');
    });
  });
}
