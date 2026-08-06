import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

import '../enums/roster_status.dart';

class Roster extends Equatable {
  Roster({
    required this.id,
    required String organizationId,
    required this.teamId,
    required this.seasonId,
    required this.name,
    this.status = RosterStatus.draft,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : organizationId = requireOrganizationId(organizationId),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String teamId;
  final String seasonId;
  final String name;
  final RosterStatus status;
  final bool isActive;
  final String organizationId;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isLocked =>
      status == RosterStatus.closed || status == RosterStatus.archived;

  bool get isCurrent => isActive && status == RosterStatus.active;

  factory Roster.fromJson(Map<String, dynamic> json) {
    return Roster(
      id: json['id']?.toString() ?? '',
      teamId: json['teamId']?.toString() ?? '',
      seasonId: json['seasonId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      status: RosterStatus.fromString(json['status']?.toString()),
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
      'teamId': teamId,
      'seasonId': seasonId,
      'name': name,
      'status': status.name,
      'isActive': isActive,
      'organizationId': organizationId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Roster copyWith({
    String? id,
    String? teamId,
    String? seasonId,
    String? name,
    RosterStatus? status,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Roster(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      seasonId: seasonId ?? this.seasonId,
      name: name ?? this.name,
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
    teamId,
    seasonId,
    name,
    status,
    isActive,
    organizationId,
    createdAt,
    updatedAt,
  ];
}
