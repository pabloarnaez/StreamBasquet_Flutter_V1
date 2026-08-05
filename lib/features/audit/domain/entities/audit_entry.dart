import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

class AuditEntry extends Equatable {
  AuditEntry({
    required this.id,
    required String organizationId,
    this.userId,
    required this.action,
    required this.resourceType,
    this.resourceId,
    Map<String, dynamic> details = const {},
    this.ipAddress,
    this.userAgent,
    DateTime? createdAt,
  }) : organizationId = requireOrganizationId(organizationId),
       details = _freezeMap(details),
       createdAt = createdAt ?? DateTime.now() {
    if (id.trim().isEmpty ||
        action.trim().isEmpty ||
        resourceType.trim().isEmpty) {
      throw ArgumentError('AuditEntry requiere id, tenant, acciÃ³n y recurso.');
    }
  }

  final String id;
  final String organizationId;
  final String? userId;
  final String action;
  final String resourceType;
  final String? resourceId;
  final Map<String, dynamic> details;
  final String? ipAddress;
  final String? userAgent;
  final DateTime createdAt;

  factory AuditEntry.fromJson(Map<String, dynamic> json) => AuditEntry(
    id: json['id']?.toString() ?? '',
    organizationId: organizationIdFromJson(json),
    userId: json['userId']?.toString(),
    action: json['action']?.toString() ?? '',
    resourceType: json['resourceType']?.toString() ?? '',
    resourceId: json['resourceId']?.toString(),
    details:
        json['details'] is Map ? json['details'] as Map<String, dynamic> : {},
    ipAddress: json['ipAddress']?.toString(),
    userAgent: json['userAgent']?.toString(),
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'organizationId': organizationId,
    'userId': userId,
    'action': action,
    'resourceType': resourceType,
    'resourceId': resourceId,
    'details': details,
    'ipAddress': ipAddress,
    'userAgent': userAgent,
    'createdAt': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    organizationId,
    userId,
    action,
    resourceType,
    resourceId,
    details,
    ipAddress,
    userAgent,
    createdAt,
  ];
}

Map<String, dynamic> _freezeMap(Map<String, dynamic> source) =>
    Map.unmodifiable(
      source.map((key, value) => MapEntry(key, _freezeValue(value))),
    );

Object? _freezeValue(Object? value) => switch (value) {
  Map<String, dynamic> map => _freezeMap(map),
  List<dynamic> list => List.unmodifiable(list.map(_freezeValue)),
  Set<dynamic> set => Set.unmodifiable(set.map(_freezeValue)),
  _ => value,
};
