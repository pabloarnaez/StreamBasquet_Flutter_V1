import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

import '../enums/membership_status.dart';

/// Membresía de un usuario en una organización con sus roles.
///
/// Es la fuente de verdad de la relación usuario ↔ organización y los roles
/// que posee dentro de ella.
class OrganizationMembership extends Equatable {
  OrganizationMembership({
    required this.id,
    required this.userId,
    required String organizationId,
    Set<String> roleIds = const {},
    this.status = MembershipStatus.active,
    this.invitedAt,
    this.joinedAt,
    this.leftAt,
    DateTime? createdAt,
  }) : organizationId = requireOrganizationId(organizationId),
       roleIds = Set.unmodifiable(roleIds),
       createdAt = createdAt ?? DateTime.now();

  final String id;
  final String userId;
  final String organizationId;

  /// Roles asignados dentro de la organización (deduplicados).
  final Set<String> roleIds;

  final MembershipStatus status;
  final DateTime? invitedAt;
  final DateTime? joinedAt;
  final DateTime? leftAt;
  final DateTime createdAt;

  bool get isActive => status == MembershipStatus.active;

  OrganizationMembership copyWith({
    Set<String>? roleIds,
    MembershipStatus? status,
    DateTime? invitedAt,
    DateTime? joinedAt,
    DateTime? leftAt,
    DateTime? createdAt,
  }) {
    return OrganizationMembership(
      id: id,
      userId: userId,
      organizationId: organizationId,
      roleIds: roleIds ?? this.roleIds,
      status: status ?? this.status,
      invitedAt: invitedAt ?? this.invitedAt,
      joinedAt: joinedAt ?? this.joinedAt,
      leftAt: leftAt ?? this.leftAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    organizationId,
    roleIds,
    status,
    invitedAt,
    joinedAt,
    leftAt,
    createdAt,
  ];
}
