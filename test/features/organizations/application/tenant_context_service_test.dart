import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/authorization/domain/entities/organization_membership.dart';
import 'package:stream_basquet/features/authorization/domain/enums/membership_status.dart';
import 'package:stream_basquet/features/organizations/application/services/tenant_context_service.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization.dart';
import 'package:stream_basquet/features/organizations/domain/entities/organization_settings.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_access_status.dart';
import 'package:stream_basquet/features/organizations/domain/enums/organization_status.dart';
import 'package:stream_basquet/features/organizations/domain/repositories/organization_repository.dart';
import 'package:stream_basquet/features/organizations/domain/repositories/organization_settings_repository.dart';
import 'package:stream_basquet/features/organizations/domain/services/cross_tenant_rules.dart';

class _FakeOrganizationRepository implements OrganizationRepository {
  _FakeOrganizationRepository(this._orgs);
  final Map<String, Organization> _orgs;

  @override
  Future<List<Organization>> getAll() async => _orgs.values.toList();

  @override
  Future<List<Organization>> getByUser(String userId) async =>
      _orgs.values.toList();

  @override
  Future<Organization?> getById(String id) async => _orgs[id];

  @override
  Future<Organization?> getBySlug(String slug) async {
    for (final org in _orgs.values) {
      if (org.slug == slug) return org;
    }
    return null;
  }

  @override
  Future<bool> existsBySlug(String slug) async => await getBySlug(slug) != null;

  @override
  Future<Organization> create(Organization organization) async {
    _orgs[organization.id] = organization;
    return organization;
  }

  @override
  Future<Organization> update(Organization organization) async {
    _orgs[organization.id] = organization;
    return organization;
  }
}

class _FakeSettingsRepository implements OrganizationSettingsRepository {
  _FakeSettingsRepository(this._settings);
  final Map<String, OrganizationSettings> _settings;

  @override
  Future<OrganizationSettings?> getByOrganization(String organizationId) async {
    return _settings[organizationId];
  }

  @override
  Future<OrganizationSettings> save(
    String organizationId,
    OrganizationSettings settings,
  ) async {
    _settings[settings.organizationId] = settings;
    return settings;
  }
}

OrganizationMembership membership({
  required String id,
  required String userId,
  required String organizationId,
  bool active = true,
}) {
  return OrganizationMembership(
    id: id,
    userId: userId,
    organizationId: organizationId,
    roleIds: const {},
    status: active ? MembershipStatus.active : MembershipStatus.removed,
    joinedAt: DateTime(2026, 1, 1),
  );
}

void main() {
  const orgA = Organization(
    id: 'org-a',
    name: 'Org A',
    slug: 'org-a',
    status: OrganizationStatus.active,
  );
  const orgB = Organization(
    id: 'org-b',
    name: 'Org B',
    slug: 'org-b',
    status: OrganizationStatus.active,
  );
  const archived = Organization(
    id: 'org-archived',
    name: 'Archivada',
    slug: 'org-archived',
    status: OrganizationStatus.archived,
  );

  TenantContextService buildService({
    List<Organization> organizations = const [orgA, orgB],
    Map<String, OrganizationSettings> settings = const {},
  }) {
    final orgs = {for (final o in organizations) o.id: o};
    final settingsMap = Map<String, OrganizationSettings>.from(settings);
    return TenantContextService(
      organizationRepository: _FakeOrganizationRepository(orgs),
      settingsRepository: _FakeSettingsRepository(settingsMap),
      crossTenantRules: const CrossTenantRules(),
    );
  }

  group('TenantContextService.resolveForUser', () {
    test('niega memberships pertenecientes a otro usuario', () async {
      final service = buildService();
      final resolution = await service.resolveForUser(
        userId: 'u-1',
        memberships: [
          membership(id: 'm-1', userId: 'u-2', organizationId: 'org-a'),
        ],
      );
      expect(
        resolution.context.accessStatus,
        OrganizationAccessStatus.accessDenied,
      );
      expect(resolution.context.organization, isNull);
    });

    test('sin membresías devuelve noOrganizations', () async {
      final service = buildService();
      final resolution = await service.resolveForUser(
        userId: 'u-1',
        memberships: const [],
      );
      expect(
        resolution.context.accessStatus,
        OrganizationAccessStatus.noOrganizations,
      );
      expect(resolution.context.organization, isNull);
    });

    test('con membresías activas resuelve la primera organización', () async {
      final service = buildService(
        settings: {'org-b': OrganizationSettings(organizationId: 'org-b')},
      );
      final resolution = await service.resolveForUser(
        userId: 'u-1',
        memberships: [
          membership(id: 'm-1', userId: 'u-1', organizationId: 'org-b'),
        ],
      );
      expect(resolution.context.accessStatus, OrganizationAccessStatus.active);
      expect(resolution.context.organization?.id, 'org-b');
      expect(resolution.context.settings, isNotNull);
      expect(resolution.selectedOrganizationId, 'org-b');
    });

    test('respeta preferredOrganizationId para seleccionar tenant', () async {
      final service = buildService();
      final resolution = await service.resolveForUser(
        userId: 'u-1',
        memberships: [
          membership(id: 'm-1', userId: 'u-1', organizationId: 'org-a'),
          membership(id: 'm-2', userId: 'u-1', organizationId: 'org-b'),
        ],
        preferredOrganizationId: 'org-b',
      );
      expect(resolution.context.organization?.id, 'org-b');
    });

    test('organización archivada reporta organizationArchived', () async {
      final service = buildService(organizations: const [archived]);
      final resolution = await service.resolveForUser(
        userId: 'u-1',
        memberships: [
          membership(id: 'm-1', userId: 'u-1', organizationId: 'org-archived'),
        ],
      );
      expect(
        resolution.context.accessStatus,
        OrganizationAccessStatus.organizationArchived,
      );
    });

    test('membresías inactivas no producen contexto activo', () async {
      final service = buildService();
      final resolution = await service.resolveForUser(
        userId: 'u-1',
        memberships: [
          membership(
            id: 'm-1',
            userId: 'u-1',
            organizationId: 'org-a',
            active: false,
          ),
        ],
      );
      expect(
        resolution.context.accessStatus,
        OrganizationAccessStatus.selectionRequired,
      );
    });
  });

  group('TenantContextService.createOrganization', () {
    test('crea organización y settings como contexto activo', () async {
      final service = buildService();
      const newOrg = Organization(
        id: 'org-new',
        name: 'Nueva',
        slug: 'nueva-org',
      );
      final settings = OrganizationSettings(organizationId: 'org-new');
      final context = await service.createOrganization(
        organization: newOrg,
        settings: settings,
      );
      expect(context.accessStatus, OrganizationAccessStatus.active);
      expect(context.organization?.id, 'org-new');
      expect(
        (await service.organizationRepository.getById('org-new'))?.id,
        'org-new',
      );
    });
  });
}
