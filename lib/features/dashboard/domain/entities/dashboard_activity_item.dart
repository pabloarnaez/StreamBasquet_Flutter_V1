import 'package:equatable/equatable.dart';

/// Elemento de actividad reciente (proveniente de auditoría).
class DashboardActivityItem extends Equatable {
  const DashboardActivityItem({
    required this.id,
    required this.action,
    required this.resourceType,
    this.resourceId,
    this.userName,
    required this.createdAt,
  });

  final String id;
  final String action;
  final String resourceType;
  final String? resourceId;
  final String? userName;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    action,
    resourceType,
    resourceId,
    userName,
    createdAt,
  ];
}
