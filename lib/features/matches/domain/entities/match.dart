import 'package:equatable/equatable.dart';

/// Entidad de partido del dominio.
class Match extends Equatable {
  /// Crea una entidad de partido inmutable.
  const Match({
    required this.id,
    required this.homeTeamId,
    required this.awayTeamId,
    this.startTime,
    this.status,
    this.venueId,
    this.tournamentId,
  });

  /// Identificador único del partido.
  final String id;

  /// Identificador del equipo local.
  final String homeTeamId;

  /// Identificador del equipo visitante.
  final String awayTeamId;

  /// Fecha y hora de inicio.
  final DateTime? startTime;

  /// Estado del partido.
  final String? status;

  /// Identificador del venue.
  final String? venueId;

  /// Identificador del torneo.
  final String? tournamentId;

  /// Convierte un mapa JSON a una entidad [Match].
  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['id']?.toString() ?? '',
      homeTeamId: json['homeTeamId']?.toString() ?? '',
      awayTeamId: json['awayTeamId']?.toString() ?? '',
      startTime:
          json['startTime'] != null
              ? DateTime.tryParse(json['startTime'].toString())
              : null,
      status: json['status']?.toString(),
      venueId: json['venueId']?.toString(),
      tournamentId: json['tournamentId']?.toString(),
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'homeTeamId': homeTeamId,
      'awayTeamId': awayTeamId,
      'startTime': startTime?.toIso8601String(),
      'status': status,
      'venueId': venueId,
      'tournamentId': tournamentId,
    };
  }

  @override
  List<Object?> get props => [
    id,
    homeTeamId,
    awayTeamId,
    startTime,
    status,
    venueId,
    tournamentId,
  ];
}
