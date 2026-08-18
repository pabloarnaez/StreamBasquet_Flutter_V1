import 'package:equatable/equatable.dart';

/// Estado deportivo de un partido visto desde el dashboard.
enum DashboardMatchState { scheduled, live, postponed, completed, cancelled }

/// Estado de la Mesa de Control para un partido.
enum DashboardControlState { none, ready, running, paused, finished }

/// Estado de las convocatorias de cada equipo para un partido.
enum DashboardConvocationState { none, draft, confirmed, locked }

/// Resumen de un partido para las secciones de "hoy" y "próximos".
class DashboardMatchSummary extends Equatable {
  const DashboardMatchSummary({
    required this.matchId,
    required this.homeTeamName,
    required this.awayTeamName,
    this.venue,
    required this.scheduledAt,
    required this.state,
    this.controlState = DashboardControlState.none,
    this.homeConvocation = DashboardConvocationState.none,
    this.awayConvocation = DashboardConvocationState.none,
    this.isLive = false,
    this.authorizedActions = const [],
  });

  final String matchId;
  final String homeTeamName;
  final String awayTeamName;
  final String? venue;
  final DateTime scheduledAt;
  final DashboardMatchState state;
  final DashboardControlState controlState;
  final DashboardConvocationState homeConvocation;
  final DashboardConvocationState awayConvocation;
  final bool isLive;
  final List<String> authorizedActions;

  /// Pendiente cuando alguna convocatoria no está `locked` (faltante, draft,
  /// confirmed sin lock o roster faltante).
  bool get hasPendingConvocations =>
      homeConvocation != DashboardConvocationState.locked ||
      awayConvocation != DashboardConvocationState.locked;

  DashboardMatchSummary copyWith({
    String? homeTeamName,
    String? awayTeamName,
    String? venue,
    DateTime? scheduledAt,
    DashboardMatchState? state,
    DashboardControlState? controlState,
    DashboardConvocationState? homeConvocation,
    DashboardConvocationState? awayConvocation,
    bool? isLive,
    List<String>? authorizedActions,
  }) {
    return DashboardMatchSummary(
      matchId: matchId,
      homeTeamName: homeTeamName ?? this.homeTeamName,
      awayTeamName: awayTeamName ?? this.awayTeamName,
      venue: venue ?? this.venue,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      state: state ?? this.state,
      controlState: controlState ?? this.controlState,
      homeConvocation: homeConvocation ?? this.homeConvocation,
      awayConvocation: awayConvocation ?? this.awayConvocation,
      isLive: isLive ?? this.isLive,
      authorizedActions: authorizedActions ?? this.authorizedActions,
    );
  }

  @override
  List<Object?> get props => [
    matchId,
    homeTeamName,
    awayTeamName,
    venue,
    scheduledAt,
    state,
    controlState,
    homeConvocation,
    awayConvocation,
    isLive,
    authorizedActions,
  ];
}

/// Estado global consolidado de la Mesa de Control para el día.
class DashboardControlSummary extends Equatable {
  const DashboardControlSummary({
    required this.value,
    this.affectedMatchIds = const [],
  });

  final DashboardControlState value;
  final List<String> affectedMatchIds;

  @override
  List<Object?> get props => [value, affectedMatchIds];
}
