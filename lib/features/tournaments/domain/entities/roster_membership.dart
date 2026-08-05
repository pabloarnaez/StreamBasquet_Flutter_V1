import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

import '../enums/roster_membership_status.dart';
import '../enums/roster_role.dart';

class RosterMembership extends Equatable {
  RosterMembership({
    required this.id,
    required String organizationId,
    required this.rosterId,
    required this.playerId,
    this.shirtNumber,
    this.role = RosterRole.player,
    required this.joinedAt,
    this.leftAt,
    this.status = RosterMembershipStatus.active,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : organizationId = requireOrganizationId(organizationId),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String rosterId;
  final String playerId;
  final int? shirtNumber;
  final RosterRole role;
  final DateTime joinedAt;
  final DateTime? leftAt;
  final RosterMembershipStatus status;
  final bool isActive;
  final String organizationId;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasValidDateRange => leftAt == null || !leftAt!.isBefore(joinedAt);

  bool get isCurrent =>
      isActive && status == RosterMembershipStatus.active && leftAt == null;

  void validate() {
    if (!hasValidDateRange) {
      throw ArgumentError(
        'La fecha de baja no puede ser anterior a la fecha de alta.',
      );
    }
  }

  RosterMembership release({DateTime? at}) {
    final releaseDate = at ?? DateTime.now();
    if (releaseDate.isBefore(joinedAt)) {
      throw ArgumentError(
        'La fecha de baja no puede ser anterior a la fecha de alta.',
      );
    }
    return copyWith(
      leftAt: releaseDate,
      status: RosterMembershipStatus.released,
      isActive: false,
      updatedAt: releaseDate,
    );
  }

  factory RosterMembership.fromJson(Map<String, dynamic> json) {
    return RosterMembership(
      id: json['id']?.toString() ?? '',
      rosterId: json['rosterId']?.toString() ?? '',
      playerId: json['playerId']?.toString() ?? '',
      shirtNumber:
          json['shirtNumber'] != null
              ? int.tryParse(json['shirtNumber'].toString())
              : null,
      role: RosterRole.fromString(json['role']?.toString()),
      joinedAt:
          DateTime.tryParse(json['joinedAt']?.toString() ?? '') ??
          DateTime.now(),
      leftAt:
          json['leftAt'] != null
              ? DateTime.tryParse(json['leftAt'].toString())
              : null,
      status: RosterMembershipStatus.fromString(json['status']?.toString()),
      isActive: json['isActive'] as bool? ?? true,
      organizationId: organizationIdFromJson(json),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rosterId': rosterId,
      'playerId': playerId,
      'shirtNumber': shirtNumber,
      'role': role.name,
      'joinedAt': joinedAt.toIso8601String(),
      'leftAt': leftAt?.toIso8601String(),
      'status': status.name,
      'isActive': isActive,
      'organizationId': organizationId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  RosterMembership copyWith({
    String? id,
    String? rosterId,
    String? playerId,
    int? shirtNumber,
    RosterRole? role,
    DateTime? joinedAt,
    DateTime? leftAt,
    RosterMembershipStatus? status,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RosterMembership(
      id: id ?? this.id,
      rosterId: rosterId ?? this.rosterId,
      playerId: playerId ?? this.playerId,
      shirtNumber: shirtNumber ?? this.shirtNumber,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
      leftAt: leftAt ?? this.leftAt,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      organizationId: organizationId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    rosterId,
    playerId,
    shirtNumber,
    role,
    joinedAt,
    leftAt,
    status,
    isActive,
    organizationId,
    createdAt,
    updatedAt,
  ];
}
