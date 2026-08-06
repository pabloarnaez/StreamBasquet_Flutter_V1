import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

import '../enums/convocation_status.dart';
import 'convocation_player.dart';

class Convocation extends Equatable {
  Convocation({
    required this.id,
    required String organizationId,
    required this.matchId,
    required this.rosterId,
    required this.teamId,
    this.status = ConvocationStatus.draft,
    this.players = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
    this.confirmedAt,
    this.lockedAt,
  }) : organizationId = requireOrganizationId(organizationId),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String matchId;
  final String rosterId;
  final String teamId;
  final ConvocationStatus status;
  final List<ConvocationPlayer> players;
  final String organizationId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? confirmedAt;
  final DateTime? lockedAt;

  bool get isEditable => status == ConvocationStatus.draft;
  String? get captainPlayerId =>
      players.where((player) => player.isCaptain).firstOrNull?.playerId;

  factory Convocation.fromJson(Map<String, dynamic> json) => Convocation(
    id: json['id']?.toString() ?? '',
    matchId: json['matchId']?.toString() ?? '',
    rosterId: json['rosterId']?.toString() ?? '',
    teamId: json['teamId']?.toString() ?? '',
    status: ConvocationStatus.fromString(json['status']?.toString()),
    players:
        (json['players'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ConvocationPlayer.fromJson)
            .toList(),
    organizationId: organizationIdFromJson(json),
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
    confirmedAt: DateTime.tryParse(json['confirmedAt']?.toString() ?? ''),
    lockedAt: DateTime.tryParse(json['lockedAt']?.toString() ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'matchId': matchId,
    'rosterId': rosterId,
    'teamId': teamId,
    'status': status.name,
    'players': players.map((player) => player.toJson()).toList(),
    'captainPlayerId': captainPlayerId,
    'organizationId': organizationId,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'confirmedAt': confirmedAt?.toIso8601String(),
    'lockedAt': lockedAt?.toIso8601String(),
  };

  Convocation copyWith({
    ConvocationStatus? status,
    List<ConvocationPlayer>? players,
    DateTime? updatedAt,
    DateTime? confirmedAt,
    DateTime? lockedAt,
  }) => Convocation(
    id: id,
    matchId: matchId,
    rosterId: rosterId,
    teamId: teamId,
    status: status ?? this.status,
    players: players ?? this.players,
    organizationId: organizationId,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    confirmedAt: confirmedAt ?? this.confirmedAt,
    lockedAt: lockedAt ?? this.lockedAt,
  );

  @override
  List<Object?> get props => [
    id,
    matchId,
    rosterId,
    teamId,
    status,
    players,
    organizationId,
    createdAt,
    updatedAt,
    confirmedAt,
    lockedAt,
  ];
}
