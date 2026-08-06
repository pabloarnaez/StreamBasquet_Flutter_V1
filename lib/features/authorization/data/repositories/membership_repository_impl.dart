import '../../domain/entities/organization_membership.dart';
import '../../domain/enums/membership_status.dart';
import '../../domain/repositories/membership_repository.dart';
import '../datasources/memory/memory_membership_datasource.dart';

/// Implementación de [MembershipRepository] sobre el datasource en memoria.
class MembershipRepositoryImpl implements MembershipRepository {
  MembershipRepositoryImpl(this._datasource);

  final MemoryMembershipDatasource _datasource;

  @override
  Future<List<OrganizationMembership>> getByUser(String userId) async {
    return _datasource.getByUser(userId).toList();
  }

  @override
  Future<OrganizationMembership?> getByUserAndOrganization({
    required String userId,
    required String organizationId,
  }) async {
    return _datasource.getByUserAndOrganization(
      userId: userId,
      organizationId: organizationId,
    );
  }

  @override
  Future<OrganizationMembership> updateStatus({
    required String organizationId,
    required String membershipId,
    required MembershipStatus status,
  }) async {
    return _datasource.updateStatus(
      organizationId: organizationId,
      membershipId: membershipId,
      status: status,
    );
  }

  @override
  Future<OrganizationMembership> assignRoles({
    required String organizationId,
    required String membershipId,
    required Set<String> roleIds,
  }) async {
    return _datasource.assignRoles(
      organizationId: organizationId,
      membershipId: membershipId,
      roleIds: roleIds,
    );
  }

  @override
  Future<OrganizationMembership> save({
    required String organizationId,
    required OrganizationMembership membership,
  }) async {
    _datasource.save(organizationId, membership);
    return membership;
  }
}
