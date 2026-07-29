import 'package:equatable/equatable.dart';

import '../enums/convocation_status.dart';
import 'convocation_player.dart';

class Convocation extends Equatable {
  Convocation({
    required this.id,
    required this.matchId,
    required this.rosterId,
    required this.teamId,
    this.status = ConvocationStatus.draft,
    this.players = const [],
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String matchId;
  final String rosterId;
  final String teamId;
  final ConvocationStatus status;
  final List<ConvocationPlayer> players;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isEditable => status == ConvocationStatus.draft;

  Convocation copyWith({
    ConvocationStatus? status,
    List<ConvocationPlayer>? players,
    DateTime? updatedAt,
  }) => Convocation(
    id: id,
    matchId: matchId,
    rosterId: rosterId,
    teamId: teamId,
    status: status ?? this.status,
    players: players ?? this.players,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [
    id,
    matchId,
    rosterId,
    teamId,
    status,
    players,
    createdAt,
    updatedAt,
  ];
}
