import 'package:equatable/equatable.dart';

/// Estado de carga de una sección del dashboard.
enum DashboardSectionLoadState { idle, loading, ready, disabled, error }

/// Estado de una sección del dashboard (independiente de las demás).
class DashboardSectionState extends Equatable {
  const DashboardSectionState({
    required this.section,
    this.loadState = DashboardSectionLoadState.idle,
    this.errorMessage,
    this.isEmpty = false,
    this.lastUpdatedAt,
  });

  final DashboardSection section;
  final DashboardSectionLoadState loadState;
  final String? errorMessage;
  final bool isEmpty;
  final DateTime? lastUpdatedAt;

  bool get isLoading => loadState == DashboardSectionLoadState.loading;
  bool get hasError => loadState == DashboardSectionLoadState.error;
  bool get isDisabled => loadState == DashboardSectionLoadState.disabled;
  bool get isReady => loadState == DashboardSectionLoadState.ready;

  DashboardSectionState copyWith({
    DashboardSectionLoadState? loadState,
    String? errorMessage,
    bool? isEmpty,
    DateTime? lastUpdatedAt,
  }) {
    return DashboardSectionState(
      section: section,
      loadState: loadState ?? this.loadState,
      errorMessage: errorMessage ?? this.errorMessage,
      isEmpty: isEmpty ?? this.isEmpty,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }

  @override
  List<Object?> get props => [
    section,
    loadState,
    errorMessage,
    isEmpty,
    lastUpdatedAt,
  ];
}

/// Secciones que componen el dashboard institucional.
enum DashboardSection {
  todayMatches,
  upcomingMatches,
  pendingConvocations,
  controlTable,
  syncStatus,
  alerts,
  metrics,
  activity,
  quickActions,
}
