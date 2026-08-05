import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/authorization/data/datasources/memory/memory_membership_datasource.dart';
import 'package:stream_basquet/features/authorization/domain/entities/organization_membership.dart';
import 'package:stream_basquet/features/authorization/domain/enums/membership_status.dart';

void main() {
  group('MemoryMembershipDatasource', () {
    late MemoryMembershipDatasource datasource;

    OrganizationMembership buildMembership({
      required String id,
      required String userId,
      required String organizationId,
      Set<String> roleIds = const {},
      MembershipStatus status = MembershipStatus.active,
    }) {
      return OrganizationMembership(
        id: id,
        userId: userId,
        organizationId: organizationId,
        roleIds: roleIds,
        status: status,
        joinedAt: DateTime(2026, 1, 1),
      );
    }

    setUp(() {
      datasource = MemoryMembershipDatasource();
    });

    test('save y getById recuperan la membresía', () {
      final membership = buildMembership(
        id: 'm-1',
        userId: 'u-1',
        organizationId: 'org-1',
      );
      datasource.save('org-1', membership);

      expect(datasource.getById('org-1', 'm-1')?.organizationId, 'org-1');
      expect(datasource.getById('org-1', 'm-x'), isNull);
    });

    test('getByUser filtra por usuario', () {
      datasource.save(
        'org-1',
        buildMembership(id: 'm-1', userId: 'u-1', organizationId: 'org-1'),
      );
      datasource.save(
        'org-2',
        buildMembership(id: 'm-2', userId: 'u-1', organizationId: 'org-2'),
      );
      datasource.save(
        'org-3',
        buildMembership(id: 'm-3', userId: 'u-2', organizationId: 'org-3'),
      );

      expect(datasource.getByUser('u-1').length, 2);
      expect(datasource.getByUser('u-2').length, 1);
    });

    test('getByUserAndOrganization encuentra combinación exacta', () {
      datasource.save(
        'org-1',
        buildMembership(id: 'm-1', userId: 'u-1', organizationId: 'org-1'),
      );

      final found = datasource.getByUserAndOrganization(
        userId: 'u-1',
        organizationId: 'org-1',
      );
      expect(found?.id, 'm-1');
      expect(
        datasource.getByUserAndOrganization(
          userId: 'u-1',
          organizationId: 'org-2',
        ),
        isNull,
      );
    });

    test('save actualiza en lugar de duplicar', () {
      datasource.save(
        'org-1',
        buildMembership(id: 'm-1', userId: 'u-1', organizationId: 'org-1'),
      );
      expect(
        () => datasource.save(
          'org-1',
          buildMembership(
            id: 'm-1',
            userId: 'u-1',
            organizationId: 'org-9',
            roleIds: const {'club_admin'},
          ),
        ),
        throwsA(isA<Exception>()),
      );

      final memberships = datasource.getByUser('u-1');
      expect(memberships.length, 1);
      expect(memberships.first.organizationId, 'org-1');
    });

    test('assignRoles actualiza los roles de la membresía', () {
      datasource.save(
        'org-1',
        buildMembership(id: 'm-1', userId: 'u-1', organizationId: 'org-1'),
      );

      final updated = datasource.assignRoles(
        organizationId: 'org-1',
        membershipId: 'm-1',
        roleIds: const {'coach', 'viewer'},
      );

      expect(updated.roleIds, {'coach', 'viewer'});
      expect(datasource.getById('org-1', 'm-1')?.roleIds, {'coach', 'viewer'});
    });

    test('assignRoles sobre membresía inexistente lanza StateError', () {
      expect(
        () => datasource.assignRoles(
          organizationId: 'org-1',
          membershipId: 'missing',
          roleIds: const {'coach'},
        ),
        throwsStateError,
      );
    });

    test('updateStatus cambia el estado de la membresía', () {
      datasource.save(
        'org-1',
        buildMembership(id: 'm-1', userId: 'u-1', organizationId: 'org-1'),
      );

      final updated = datasource.updateStatus(
        organizationId: 'org-1',
        membershipId: 'm-1',
        status: MembershipStatus.removed,
      );

      expect(updated.status, MembershipStatus.removed);
      expect(datasource.getById('org-1', 'm-1')?.isActive, isFalse);
    });

    test('seed no duplica membresías existentes', () {
      final membership = buildMembership(
        id: 'm-1',
        userId: 'u-1',
        organizationId: 'org-1',
      );
      datasource.seed([membership]);
      datasource.seed([membership]);

      expect(datasource.getByUser('u-1').length, 1);
    });
  });
}
