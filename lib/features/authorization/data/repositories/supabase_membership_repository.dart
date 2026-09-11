import '../../domain/entities/organization_membership.dart';
import '../../domain/enums/membership_status.dart';
import '../../domain/repositories/membership_repository.dart';
import '../datasources/supabase/membership_remote_gateway.dart';

/// Repositorio de membresías sobre Supabase (bootstrap remoto).
///
/// La lectura ([getByUser]) es la vía por la que se resuelve el contexto de
/// tenant del usuario autenticado. Las operaciones administrativas de
/// mutación quedan reservadas a su datasource de escritura (SB-025.2B) y
/// lanzan un error explícito si se invocan antes de estar disponibles.
class SupabaseMembershipRepository implements MembershipRepository {
  SupabaseMembershipRepository(this._gateway);

  final MembershipRemoteGateway _gateway;

  @override
  Future<List<OrganizationMembership>> getByUser(String userId) async {
    final rows = await _gateway.selectByUser(userId);
    return rows.map(OrganizationMembership.fromJson).toList(growable: false);
  }

  @override
  Future<OrganizationMembership?> getByUserAndOrganization({
    required String userId,
    required String organizationId,
  }) async {
    final memberships = await getByUser(userId);
    for (final membership in memberships) {
      if (membership.organizationId == organizationId) return membership;
    }
    return null;
  }

  @override
  Future<OrganizationMembership> updateStatus({
    required String organizationId,
    required String membershipId,
    required MembershipStatus status,
  }) {
    return _unsupported('updateStatus');
  }

  @override
  Future<OrganizationMembership> assignRoles({
    required String organizationId,
    required String membershipId,
    required Set<String> roleIds,
  }) {
    return _unsupported('assignRoles');
  }

  @override
  Future<OrganizationMembership> save({
    required String organizationId,
    required OrganizationMembership membership,
  }) {
    return _unsupported('save');
  }

  Never _unsupported(String operation) {
    throw UnsupportedError(
      'SupabaseMembershipRepository.$operation se implementa en SB-025.2B '
      '(persistencia funcional).',
    );
  }
}
