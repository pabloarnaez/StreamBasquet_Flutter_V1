import 'package:equatable/equatable.dart';

/// Entidad de estadística del dominio.
class Statistic extends Equatable {
  /// Crea una entidad de estadística inmutable.
  const Statistic({
    required this.id,
    required this.playerId,
    this.points = 0,
    this.rebounds = 0,
    this.assists = 0,
  });

  /// Identificador único.
  final String id;

  /// Identificador del jugador asociado.
  final String playerId;

  /// Puntos registrados.
  final int points;

  /// Rebotes registrados.
  final int rebounds;

  /// Asistencias registradas.
  final int assists;

  /// Convierte un mapa JSON a una entidad [Statistic].
  factory Statistic.fromJson(Map<String, dynamic> json) {
    return Statistic(
      id: json['id']?.toString() ?? '',
      playerId: json['playerId']?.toString() ?? '',
      points:
          json['points'] != null
              ? int.tryParse(json['points'].toString()) ?? 0
              : 0,
      rebounds:
          json['rebounds'] != null
              ? int.tryParse(json['rebounds'].toString()) ?? 0
              : 0,
      assists:
          json['assists'] != null
              ? int.tryParse(json['assists'].toString()) ?? 0
              : 0,
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'playerId': playerId,
      'points': points,
      'rebounds': rebounds,
      'assists': assists,
    };
  }

  @override
  List<Object?> get props => [id, playerId, points, rebounds, assists];
}
