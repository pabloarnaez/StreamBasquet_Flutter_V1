import 'package:equatable/equatable.dart';

/// Entidad de temporada del dominio.
class Season extends Equatable {
  /// Crea una entidad de temporada inmutable.
  const Season({
    required this.id,
    required this.name,
    this.startDate,
    this.endDate,
  });

  /// Identificador único de la temporada.
  final String id;

  /// Nombre de la temporada.
  final String name;

  /// Fecha de inicio.
  final DateTime? startDate;

  /// Fecha de fin.
  final DateTime? endDate;

  /// Convierte un mapa JSON a una entidad [Season].
  factory Season.fromJson(Map<String, dynamic> json) {
    return Season(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      startDate: json['startDate'] != null ? DateTime.tryParse(json['startDate'].toString()) : null,
      endDate: json['endDate'] != null ? DateTime.tryParse(json['endDate'].toString()) : null,
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, name, startDate, endDate];
}
