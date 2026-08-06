import '../entities/organization_membership.dart';
import '../enums/membership_status.dart';

/// Contrato de repositorio de membresías.
abstract interface class MembershipRepository {
  /// Devuelve las membresías de un usuario.
  Future<List<OrganizationMembership>> getByUser(String userId);

  /// Devuelve la membresía de un usuario en una organización.
  Future<OrganizationMembership?> getByUserAndOrganization({
    required String userId,
    required String organizationId,
  });

  /// Actualiza el estado de una membresía.
  Future<OrganizationMembership> updateStatus({
    required String organizationId,
    required String membershipId,
    required MembershipStatus status,
  });

  /// Asigna roles a una membresía (deduplicando).
  Future<OrganizationMembership> assignRoles({
    required String organizationId,
    required String membershipId,
    required Set<String> roleIds,
  });

  /// Guarda una membresía nueva.
  Future<OrganizationMembership> save({
    required String organizationId,
    required OrganizationMembership membership,
  });
}
