import '../../../authorization/domain/entities/organization_membership.dart';
import '../../../authorization/domain/enums/membership_status.dart';

/// Ids de usuarios demo usados por los mocks multi-tenant.
class MockTenantUsers {
  MockTenantUsers._();

  static const String organizationAdmin = 'user-demo-admin';
  static const String multiTenant = 'user-demo-multi';
  static const String noOrg = 'user-demo-noorg';
}

/// Membresías demo que conectan usuarios con organizaciones multi-tenant.
///
/// `organizationAdmin` pertenece solo a `org-a`; `multiTenant` pertenece a
/// `org-a` y `org-b` (para probar conmutación); `noOrg` no pertenece a ninguna.
final List<OrganizationMembership> mockTenantMemberships = [
  OrganizationMembership(
    id: 'm-admin-orga',
    userId: MockTenantUsers.organizationAdmin,
    organizationId: 'org-a',
    roleIds: {'organization_admin'},
    status: MembershipStatus.active,
    invitedAt: DateTime(2026, 1, 10),
    joinedAt: DateTime(2026, 1, 15),
    createdAt: DateTime(2026, 1, 10),
  ),
  OrganizationMembership(
    id: 'm-multi-orga',
    userId: MockTenantUsers.multiTenant,
    organizationId: 'org-a',
    roleIds: {'club_admin'},
    status: MembershipStatus.active,
    invitedAt: DateTime(2026, 1, 10),
    joinedAt: DateTime(2026, 1, 15),
    createdAt: DateTime(2026, 1, 10),
  ),
  OrganizationMembership(
    id: 'm-multi-orgb',
    userId: MockTenantUsers.multiTenant,
    organizationId: 'org-b',
    roleIds: {'table_official'},
    status: MembershipStatus.active,
    invitedAt: DateTime(2026, 2, 1),
    joinedAt: DateTime(2026, 2, 5),
    createdAt: DateTime(2026, 2, 1),
  ),
];
