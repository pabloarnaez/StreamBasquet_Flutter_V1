import 'package:equatable/equatable.dart';

/// Tipo de métrica básica del dashboard.
enum DashboardMetricKind {
  todayMatches,
  upcomingMatches,
  pendingConvocations,
  finishedThisWeek,
  pendingSync,
  activeTeams,
  activePlayers,
}

/// Métrica básica (sin analytics avanzados).
class DashboardMetric extends Equatable {
  const DashboardMetric({
    required this.kind,
    required this.label,
    required this.value,
  });

  final DashboardMetricKind kind;
  final String label;
  final int value;

  @override
  List<Object?> get props => [kind, label, value];
}
