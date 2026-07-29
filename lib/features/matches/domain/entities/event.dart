import 'package:equatable/equatable.dart';

/// Entidad de evento del partido.
class Event extends Equatable {
  /// Crea una entidad de evento inmutable.
  const Event({
    required this.id,
    required this.matchId,
    required this.type,
    this.playerId,
    this.timestamp,
  });

  /// Identificador único del evento.
  final String id;

  /// Identificador del partido asociado.
  final String matchId;

  /// Tipo de evento.
  final String type;

  /// Identificador del jugador involucrado.
  final String? playerId;

  /// Marca de tiempo del evento.
  final DateTime? timestamp;

  /// Convierte un mapa JSON a una entidad [Event].
  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id']?.toString() ?? '',
      matchId: json['matchId']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      playerId: json['playerId']?.toString(),
      timestamp:
          json['timestamp'] != null
              ? DateTime.tryParse(json['timestamp'].toString())
              : null,
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'matchId': matchId,
      'type': type,
      'playerId': playerId,
      'timestamp': timestamp?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, matchId, type, playerId, timestamp];
}
