import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/organizations/domain/entities/organization.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_access_status.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_module.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_status.dart';
import 'package:stream_basquet/features/organizations/domain/services/cross_tenant_rules.dart';

void main() {
  const rules = CrossTenantRules();

  group('CrossTenantRules.evaluateAccess', () {
    const activeOrg = Organization(
      id: 'org-a',
      name: 'Org A',
      slug: 'org-a',
      status: OrganizationStatus.active,
    );
    const archivedOrg = Organization(
      id: 'org-archived',
      name: 'Org Archivada',
      slug: 'org-archived',
      status: OrganizationStatus.archived,
    );

    test('otorga acceso a una organización activa siendo miembro', () {
      final decision = rules.evaluateAccess(
        organizationId: activeOrg.id,
        organization: activeOrg,
        isMember: true,
      );
      expect(decision.accessStatus, OrganizationAccessStatus.active);
      expect(decision.isGranted, isTrue);
    });

    test('niega acceso cuando no se es miembro', () {
      final decision = rules.evaluateAccess(
        organizationId: activeOrg.id,
        organization: activeOrg,
        isMember: false,
      );
      expect(decision.accessStatus, OrganizationAccessStatus.accessDenied);
      expect(decision.isGranted, isFalse);
    });

    test('reporta archivada una organización archivada', () {
      final decision = rules.evaluateAccess(
        organizationId: archivedOrg.id,
        organization: archivedOrg,
        isMember: true,
      );
      expect(
        decision.accessStatus,
        OrganizationAccessStatus.organizationArchived,
      );
    });
  });

  group('CrossTenantRules.isOwnedByActiveTenant', () {
    test('verifica que la entidad pertenezca al tenant activo', () {
      expect(
        rules.isOwnedByActiveTenant(
          entityOrganizationId: 'org-a',
          activeOrganizationId: 'org-a',
        ),
        isTrue,
      );
      expect(
        rules.isOwnedByActiveTenant(
          entityOrganizationId: 'org-b',
          activeOrganizationId: 'org-a',
        ),
        isFalse,
      );
      expect(
        rules.isOwnedByActiveTenant(
          entityOrganizationId: 'org-a',
          activeOrganizationId: null,
        ),
        isFalse,
      );
    });

    test('ensureOwnedByActiveTenant lanza ante acceso cross-tenant', () {
      expect(
        () => rules.ensureOwnedByActiveTenant(
          entityOrganizationId: 'org-b',
          activeOrganizationId: 'org-a',
          entityLabel: 'Club',
        ),
        throwsStateError,
      );
      expect(
        () => rules.ensureOwnedByActiveTenant(
          entityOrganizationId: 'org-a',
          activeOrganizationId: 'org-a',
          entityLabel: 'Club',
        ),
        returnsNormally,
      );
    });
  });

  group('CrossTenantRules.ensureSettingsTenantStable', () {
    test('rechaza mover settings a otra organización', () {
      const existing = OrganizationSettings(organizationId: 'org-a');
      const updated = OrganizationSettings(organizationId: 'org-b');
      expect(
        () => rules.ensureSettingsTenantStable(
          existing: existing,
          updated: updated,
        ),
        throwsStateError,
      );
    });

    test('permite actualizar settings del mismo tenant', () {
      const existing = OrganizationSettings(organizationId: 'org-a');
      const updated = OrganizationSettings(organizationId: 'org-a');
      expect(
        () => rules.ensureSettingsTenantStable(
          existing: existing,
          updated: updated,
        ),
        returnsNormally,
      );
    });
  });

  group('CrossTenantRules.filterAccessible', () {
    test('devuelve solo organizaciones accesibles', () {
      const orgA = Organization(id: 'org-a', name: 'A', slug: 'a');
      const orgB = Organization(id: 'org-b', name: 'B', slug: 'b');
      final accessible = rules.filterAccessible(
        all: const [orgA, orgB],
        organizationIds: const {'org-b'},
      );
      expect(accessible.map((o) => o.id), ['org-b']);
    });
  });

  group('Organization y OrganizationSettings', () {
    test('Organization round trip JSON preserva tenant', () {
      const org = Organization(
        id: 'org-a',
        name: 'Asociación Capital',
        slug: 'asociacion-capital',
        primaryColor: '#1E88E5',
        status: OrganizationStatus.active,
      );
      final restored = Organization.fromJson(org.toJson());
      expect(restored, org);
      expect(restored.slug, 'asociacion-capital');
    });

    test('OrganizationSettings round trip JSON preserva módulos', () {
      const settings = OrganizationSettings(
        organizationId: 'org-a',
        modules: {OrganizationModule.clubs, OrganizationModule.seasons},
        publicProfileEnabled: true,
      );
      final restored = OrganizationSettings.fromJson(settings.toJson());
      expect(restored.organizationId, 'org-a');
      expect(restored.modules, contains(OrganizationModule.clubs));
      expect(restored.modules, isNot(contains(OrganizationModule.matches)));
      expect(restored.isModuleEnabled(OrganizationModule.seasons), isTrue);
      expect(restored.publicProfileEnabled, isTrue);
    });

    test('Organization isArchived detecta estado archivado', () {
      const archived = Organization(
        id: 'x',
        name: 'X',
        slug: 'x',
        status: OrganizationStatus.archived,
      );
      expect(archived.isArchived, isTrue);
      expect(archived.isActive, isFalse);
    });
  });
}
