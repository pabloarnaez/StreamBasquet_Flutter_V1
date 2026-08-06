import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

import '../enums/season_status.dart';

class Season extends Equatable {
  Season({
    required this.id,
    required String organizationId,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.status = SeasonStatus.draft,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : organizationId = requireOrganizationId(organizationId),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final SeasonStatus status;
  final bool isActive;
  final String organizationId;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasValidDateRange => startDate.isBefore(endDate);

  bool get acceptsNewMemberships =>
      isActive &&
      status != SeasonStatus.completed &&
      status != SeasonStatus.archived;

  void validate() {
    if (!hasValidDateRange) {
      throw ArgumentError(
        'La fecha de inicio debe ser anterior a la fecha de fin.',
      );
    }
  }

  factory Season.fromJson(Map<String, dynamic> json) {
    return Season(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      startDate:
          DateTime.tryParse(json['startDate']?.toString() ?? '') ??
          DateTime.now(),
      endDate:
          DateTime.tryParse(json['endDate']?.toString() ?? '') ??
          DateTime.now(),
      status: SeasonStatus.fromString(json['status']?.toString()),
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
      'name': name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'status': status.name,
      'isActive': isActive,
      'organizationId': organizationId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Season copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    SeasonStatus? status,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Season(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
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
    name,
    startDate,
    endDate,
    status,
    isActive,
    organizationId,
    createdAt,
    updatedAt,
  ];
}
