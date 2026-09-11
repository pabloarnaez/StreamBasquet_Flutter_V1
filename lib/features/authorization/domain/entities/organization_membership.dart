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

  factory OrganizationMembership.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roleIds'];
    final statusName = json['status']?.toString() ?? 'active';
    return OrganizationMembership(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      organizationId: json['organizationId']?.toString() ?? '',
      roleIds: {
        if (rawRoles is List)
          for (final role in rawRoles) role.toString(),
      },
      status: MembershipStatus.values.firstWhere(
        (status) => status.name == statusName,
        orElse: () => MembershipStatus.active,
      ),
      invitedAt: _tryParseDate(json['invitedAt']),
      joinedAt: _tryParseDate(json['joinedAt']),
      leftAt: _tryParseDate(json['leftAt']),
      createdAt: _tryParseDate(json['createdAt']),
    );
  }

  static DateTime? _tryParseDate(Object? value) =>
      DateTime.tryParse(value?.toString() ?? '');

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
