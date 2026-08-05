import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/audit/data/datasources/memory/memory_audit_datasource.dart';
import 'package:stream_basquet/features/authorization/data/datasources/memory/memory_membership_datasource.dart';
import 'package:stream_basquet/features/organizations/application/services/organization_provisioning_service.dart';
import 'package:stream_basquet/features/organizations/application/services/organization_provisioning_exceptions.dart';
import 'package:stream_basquet/features/organizations/data/datasources/memory/memory_organization_datasource.dart';
import 'package:stream_basquet/features/organizations/data/datasources/memory/memory_organization_settings_datasource.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';

void main() {
  const organization = Organization(
    id: 'org-new',
    name: 'Nueva organización',
    slug: 'nueva-organizacion',
  );
  final organizationSettings = OrganizationSettings(
    organizationId: organization.id,
  );

  group('OrganizationProvisioningService', () {
    for (final failingStep in OrganizationProvisioningStep.values) {
      test('rollback completo si falla ${failingStep.name}', () async {
        final organizations = MemoryOrganizationDatasource();
        final settings = MemoryOrganizationSettingsDatasource();
        final memberships = MemoryMembershipDatasource();
        final audit = MemoryAuditDatasource();
        final service = OrganizationProvisioningService(
          organizations: organizations,
          settings: settings,
          memberships: memberships,
          audit: audit,
          beforeStep: (step) {
            if (step == failingStep) throw StateError('fallo inyectado');
          },
        );

        await expectLater(
          service.provision(
            organization: organization,
            organizationSettings: organizationSettings,
            actorId: 'user-1',
            idempotencyKey: 'attempt-${failingStep.name}',
          ),
          throwsA(isA<ProvisioningFailed>()),
        );

        expect(organizations.getById(organization.id), isNull);
        expect(organizations.getBySlug(organization.slug), isNull);
        expect(settings.getByOrganization(organization.id), isNull);
        expect(
          memberships.getByUserAndOrganization(
            userId: 'user-1',
            organizationId: organization.id,
          ),
          isNull,
        );
        expect(audit.getByOrganization(organization.id), isEmpty);
      });
    }

    test('fallo en selección de tenant dispara rollback completo', () async {
      final organizations = MemoryOrganizationDatasource();
      final settings = MemoryOrganizationSettingsDatasource();
      final memberships = MemoryMembershipDatasource();
      final audit = MemoryAuditDatasource();
      final selected = <String>[];
      final service = OrganizationProvisioningService(
        organizations: organizations,
        settings: settings,
        memberships: memberships,
        audit: audit,
        onSelectActive: (result) async {
          selected.add(result.organization.id);
          throw StateError('selección fallida');
        },
      );

      await expectLater(
        service.provision(
          organization: organization,
          organizationSettings: organizationSettings,
          actorId: 'user-1',
          idempotencyKey: 'selection-fail',
        ),
        throwsA(isA<ProvisioningFailed>()),
      );

      expect(organizations.getById(organization.id), isNull);
      expect(organizations.getBySlug(organization.slug), isNull);
      expect(settings.getByOrganization(organization.id), isNull);
      expect(memberships.getByUser('user-1'), isEmpty);
      expect(audit.getByOrganization(organization.id), isEmpty);
    });

    test('doble submit con key estable crea una sola organización', () async {
      final organizations = MemoryOrganizationDatasource();
      final settings = MemoryOrganizationSettingsDatasource();
      final memberships = MemoryMembershipDatasource();
      final audit = MemoryAuditDatasource();
      final service = OrganizationProvisioningService(
        organizations: organizations,
        settings: settings,
        memberships: memberships,
        audit: audit,
        now: () => DateTime.utc(2026, 8, 5),
      );

      final first = service.provision(
        organization: organization,
        organizationSettings: organizationSettings,
        actorId: 'user-1',
        idempotencyKey: 'create-org-new',
      );
      final second = service.provision(
        organization: organization,
        organizationSettings: organizationSettings,
        actorId: 'user-1',
        idempotencyKey: 'create-org-new',
      );

      expect(identical(first, second), isTrue);
      await Future.wait([first, second]);
      expect(organizations.getAll(), hasLength(1));
      expect(settings.getByOrganization(organization.id), isNotNull);
      expect(memberships.getByUser('user-1'), hasLength(1));
      expect(audit.getByOrganization(organization.id), hasLength(1));
    });

    test('slug ya en uso lanza DuplicateOrganization', () async {
      final organizations = MemoryOrganizationDatasource();
      final settings = MemoryOrganizationSettingsDatasource();
      final memberships = MemoryMembershipDatasource();
      final audit = MemoryAuditDatasource();
      final service = OrganizationProvisioningService(
        organizations: organizations,
        settings: settings,
        memberships: memberships,
        audit: audit,
      );

      await service.provision(
        organization: organization,
        organizationSettings: organizationSettings,
        actorId: 'user-1',
        idempotencyKey: 'dup-first',
      );
      const sameSlugOtherOrg = Organization(
        id: 'org-dup',
        name: 'Otro',
        slug: 'nueva-organizacion',
      );
      await expectLater(
        service.provision(
          organization: sameSlugOtherOrg,
          organizationSettings: OrganizationSettings(organizationId: 'org-dup'),
          actorId: 'user-2',
          idempotencyKey: 'dup-second',
        ),
        throwsA(isA<DuplicateOrganization>()),
      );
      expect(organizations.getById('org-dup'), isNull);
    });

    test('una key fallida se libera para reintento seguro', () async {
      var fail = true;
      final organizations = MemoryOrganizationDatasource();
      final service = OrganizationProvisioningService(
        organizations: organizations,
        settings: MemoryOrganizationSettingsDatasource(),
        memberships: MemoryMembershipDatasource(),
        audit: MemoryAuditDatasource(),
        beforeStep: (step) {
          if (fail && step == OrganizationProvisioningStep.settings) {
            throw StateError('fallo transitorio');
          }
        },
      );

      Future<void> run() async {
        await service.provision(
          organization: organization,
          organizationSettings: organizationSettings,
          actorId: 'user-1',
          idempotencyKey: 'retryable-key',
        );
      }

      await expectLater(run(), throwsA(isA<ProvisioningFailed>()));
      fail = false;
      await run();
      expect(organizations.getAll(), hasLength(1));
    });
  });
}
