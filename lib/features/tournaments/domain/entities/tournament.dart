import 'package:equatable/equatable.dart';

/// Entidad de torneo del dominio.
class Tournament extends Equatable {
  /// Crea una entidad de torneo inmutable.
  const Tournament({
    required this.id,
    required this.name,
    this.startDate,
    this.endDate,
    this.seasonId,
  });

  /// Identificador único del torneo.
  final String id;

  /// Nombre del torneo.
  final String name;

  /// Fecha de inicio.
  final DateTime? startDate;

  /// Fecha de fin.
  final DateTime? endDate;

  /// Identificador de la temporada asociada.
  final String? seasonId;

  /// Convierte un mapa JSON a una entidad [Tournament].
  factory Tournament.fromJson(Map<String, dynamic> json) {
    return Tournament(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      startDate:
          json['startDate'] != null
              ? DateTime.tryParse(json['startDate'].toString())
              : null,
      endDate:
          json['endDate'] != null
              ? DateTime.tryParse(json['endDate'].toString())
              : null,
      seasonId: json['seasonId']?.toString(),
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'seasonId': seasonId,
    };
  }

  @override
  List<Object?> get props => [id, name, startDate, endDate, seasonId];
}
