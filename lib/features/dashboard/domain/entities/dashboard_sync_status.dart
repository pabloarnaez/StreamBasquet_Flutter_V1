import 'package:equatable/equatable.dart';

/// Estado global de sync/live del tenant.
enum DashboardSyncStatusValue {
  live,
  offline,
  reconnecting,
  pending,
  conflict,
  sequenceGap,
  idle,
}

/// Resumen de estado de sync/live del dashboard.
class DashboardSyncStatus extends Equatable {
  const DashboardSyncStatus({
    required this.value,
    this.pendingCount = 0,
    this.conflictCount = 0,
    this.sequenceGap = false,
    this.lastSyncAt,
  });

  final DashboardSyncStatusValue value;
  final int pendingCount;
  final int conflictCount;
  final bool sequenceGap;

  /// Última sincronización exitosa conocida.
  final DateTime? lastSyncAt;

  bool get hasPending => pendingCount > 0;
  bool get hasConflict => conflictCount > 0;

  DashboardSyncStatus copyWith({
    DashboardSyncStatusValue? value,
    int? pendingCount,
    int? conflictCount,
    bool? sequenceGap,
    DateTime? lastSyncAt,
  }) {
    return DashboardSyncStatus(
      value: value ?? this.value,
      pendingCount: pendingCount ?? this.pendingCount,
      conflictCount: conflictCount ?? this.conflictCount,
      sequenceGap: sequenceGap ?? this.sequenceGap,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    );
  }

  @override
  List<Object?> get props => [
    value,
    pendingCount,
    conflictCount,
    sequenceGap,
    lastSyncAt,
  ];
}
