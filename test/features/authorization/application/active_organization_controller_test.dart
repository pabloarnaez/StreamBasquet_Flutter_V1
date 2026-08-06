import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/authorization/application/controllers/active_organization_controller.dart';
import 'package:stream_basquet/features/authorization/application/providers/authorization_providers.dart';
import 'package:stream_basquet/features/authorization/domain/catalog/role_catalog.dart';
import 'package:stream_basquet/features/organizations/data/mocks/mock_tenant_memberships.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_access_status.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() => container.dispose());

  ActiveOrganizationController controller() =>
      container.read(activeOrganizationControllerProvider.notifier);

  group('ActiveOrganizationController multi-tenant (SB-023)', () {
    test('usuario sin membresías queda en noOrganizations', () async {
      await controller().loadMemberships(MockTenantUsers.noOrg);
      final state = container.read(activeOrganizationControllerProvider);
      expect(state.accessStatus, OrganizationAccessStatus.noOrganizations);
      expect(state.hasActiveOrganization, isFalse);
      expect(state.organizations, isEmpty);
    });

    test('usuario con membresía activa resuelve organización y rol', () async {
      await controller().loadMemberships(MockTenantUsers.organizationAdmin);
      final state = container.read(activeOrganizationControllerProvider);
      expect(state.accessStatus, OrganizationAccessStatus.active);
      expect(state.activeOrganizationId, 'org-a');
      expect(state.activeOrganization?.slug, 'asociacion-capital');
      expect(
        state.roles.map((r) => r.code),
        contains(SystemRoleCode.organizationAdmin),
      );
      expect(state.activeOrganizationSettings, isNotNull);
    });

    test('switchOrganization cambia de tenant y recalcula roles', () async {
      await controller().loadMemberships(MockTenantUsers.multiTenant);
      final initial = container.read(activeOrganizationControllerProvider);
      expect(initial.activeOrganizationId, 'org-a');

      final switching = controller().switchOrganization('org-b');
      final loading = container.read(activeOrganizationControllerProvider);
      expect(loading.isLoading, isTrue);
      expect(loading.activeOrganizationId, isNull);
      expect(loading.activeOrganization, isNull);
      await switching;
      final after = container.read(activeOrganizationControllerProvider);
      expect(after.activeOrganizationId, 'org-b');
      expect(after.activeOrganization?.slug, 'liga-litoral');
      expect(
        after.roles.map((r) => r.code),
        contains(SystemRoleCode.tableOfficial),
      );
    });

    test('clear limpia el contexto', () async {
      await controller().loadMemberships(MockTenantUsers.organizationAdmin);
      controller().clear();
      final state = container.read(activeOrganizationControllerProvider);
      expect(state.hasActiveOrganization, isFalse);
      expect(state.organizations, isEmpty);
    });

    test('createOrganization activa el nuevo tenant solo al éxito', () async {
      await controller().loadMemberships(MockTenantUsers.organizationAdmin);
      const newOrg = Organization(
        id: 'org-created',
        name: 'Club Nuevo',
        slug: 'club-nuevo',
      );
      await controller().createOrganization(
        organization: newOrg,
        settings: OrganizationSettings(organizationId: 'org-created'),
        actorId: MockTenantUsers.organizationAdmin,
        idempotencyKey: 'create-config-id',
      );
      final state = container.read(activeOrganizationControllerProvider);
      expect(state.activeOrganizationId, 'org-created');
      expect(state.activeOrganization?.slug, 'club-nuevo');
      expect(state.accessStatus, OrganizationAccessStatus.active);
      expect(
        state.roles.map((r) => r.code),
        contains(SystemRoleCode.organizationAdmin),
      );
    });

    test(
      'createOrganization fallida restaura el contexto previo sin quedar en loading',
      () async {
        await controller().loadMemberships(MockTenantUsers.organizationAdmin);
        const newOrg = Organization(
          id: 'org-broken',
          name: 'Club Roto',
          slug: 'club-roto',
        );
        // Settings de otro tenant: la provisión falla antes de persistir y el
        // controlador debe restaurar el contexto previo.
        await expectLater(
          controller().createOrganization(
            organization: newOrg,
            settings: OrganizationSettings(organizationId: 'org-otra'),
            actorId: MockTenantUsers.organizationAdmin,
            idempotencyKey: 'create-fail-id',
          ),
          throwsA(isA<ArgumentError>()),
        );
        final state = container.read(activeOrganizationControllerProvider);
        expect(state.isLoading, isFalse);
        expect(state.activeOrganizationId, 'org-a');
        expect(state.hasActiveOrganization, isTrue);
      },
    );
  });
}
