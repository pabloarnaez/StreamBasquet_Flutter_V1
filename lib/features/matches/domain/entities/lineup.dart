import 'package:equatable/equatable.dart';

/// Entidad de alineación del partido.
class Lineup extends Equatable {
  /// Crea una entidad de alineación inmutable.
  const Lineup({
    required this.id,
    required this.matchId,
    required this.playerId,
    this.position,
    this.isStarter = false,
  });

  /// Identificador único.
  final String id;

  /// Identificador del partido asociado.
  final String matchId;

  /// Identificador del jugador.
  final String playerId;

  /// Posición dentro de la alineación.
  final String? position;

  /// Indica si el jugador fue titular.
  final bool isStarter;

  /// Convierte un mapa JSON a una entidad [Lineup].
  factory Lineup.fromJson(Map<String, dynamic> json) {
    return Lineup(
      id: json['id']?.toString() ?? '',
      matchId: json['matchId']?.toString() ?? '',
      playerId: json['playerId']?.toString() ?? '',
      position: json['position']?.toString(),
      isStarter: json['isStarter'] == true,
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'matchId': matchId,
      'playerId': playerId,
      'position': position,
      'isStarter': isStarter,
    };
  }

  @override
  List<Object?> get props => [id, matchId, playerId, position, isStarter];
}
