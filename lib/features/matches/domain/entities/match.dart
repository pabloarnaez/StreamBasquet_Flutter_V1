import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

import '../enums/match_status.dart';

class Match extends Equatable {
  Match({
    required this.id,
    required String organizationId,
    required this.seasonId,
    required this.homeTeamId,
    required this.awayTeamId,
    required this.scheduledAt,
    this.venue,
    this.status = MatchStatus.draft,
    this.round,
    this.matchNumber,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.cancelledAt,
    this.cancellationReason,
  }) : organizationId = requireOrganizationId(organizationId),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String seasonId;
  final String homeTeamId;
  final String awayTeamId;
  final DateTime scheduledAt;
  final String? venue;
  final MatchStatus status;
  final int? round;
  final int? matchNumber;
  final String? notes;
  final String organizationId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;

  bool get isCancellable =>
      status == MatchStatus.draft ||
      status == MatchStatus.scheduled ||
      status == MatchStatus.postponed;

  bool get isEditable =>
      status == MatchStatus.draft ||
      status == MatchStatus.scheduled ||
      status == MatchStatus.postponed;

  bool get isRescheduleable =>
      status == MatchStatus.scheduled || status == MatchStatus.postponed;

  bool get isCompleted => status == MatchStatus.completed;

  bool get sameOpponent => homeTeamId == awayTeamId;

  bool get hasValidTeams => homeTeamId.isNotEmpty && awayTeamId.isNotEmpty;

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id']?.toString() ?? '',
      seasonId: json['seasonId']?.toString() ?? '',
      homeTeamId: json['homeTeamId']?.toString() ?? '',
      awayTeamId: json['awayTeamId']?.toString() ?? '',
      scheduledAt:
          DateTime.tryParse(json['scheduledAt']?.toString() ?? '') ??
          DateTime.now(),
      venue: json['venue']?.toString(),
      status: MatchStatus.fromString(json['status']?.toString()),
      round:
          json['round'] != null ? int.tryParse(json['round'].toString()) : null,
      matchNumber:
          json['matchNumber'] != null
              ? int.tryParse(json['matchNumber'].toString())
              : null,
      notes: json['notes']?.toString(),
      organizationId: organizationIdFromJson(json),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
      cancelledAt:
          json['cancelledAt'] != null
              ? DateTime.tryParse(json['cancelledAt'].toString())
              : null,
      cancellationReason: json['cancellationReason']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seasonId': seasonId,
      'homeTeamId': homeTeamId,
      'awayTeamId': awayTeamId,
      'scheduledAt': scheduledAt.toIso8601String(),
      'venue': venue,
      'status': status.name,
      'round': round,
      'matchNumber': matchNumber,
      'notes': notes,
      'organizationId': organizationId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'cancelledAt': cancelledAt?.toIso8601String(),
      'cancellationReason': cancellationReason,
    };
  }

  Match copyWith({
    String? id,
    String? seasonId,
    String? homeTeamId,
    String? awayTeamId,
    DateTime? scheduledAt,
    String? venue,
    MatchStatus? status,
    int? round,
    int? matchNumber,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? cancelledAt,
    String? cancellationReason,
  }) {
    return Match(
      id: id ?? this.id,
      seasonId: seasonId ?? this.seasonId,
      homeTeamId: homeTeamId ?? this.homeTeamId,
      awayTeamId: awayTeamId ?? this.awayTeamId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      venue: venue ?? this.venue,
      status: status ?? this.status,
      round: round ?? this.round,
      matchNumber: matchNumber ?? this.matchNumber,
      notes: notes ?? this.notes,
      organizationId: organizationId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
    );
  }

  @override
  List<Object?> get props => [
    id,
    seasonId,
    homeTeamId,
    awayTeamId,
    scheduledAt,
    venue,
    status,
    round,
    matchNumber,
    notes,
    organizationId,
    createdAt,
    updatedAt,
    cancelledAt,
    cancellationReason,
  ];
}
