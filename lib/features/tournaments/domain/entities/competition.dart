import 'package:equatable/equatable.dart';

/// Entidad de competición del dominio.
class Competition extends Equatable {
  /// Crea una entidad de competición inmutable.
  const Competition({
    required this.id,
    required this.name,
    this.tournamentId,
    this.type,
  });

  /// Identificador único.
  final String id;

  /// Nombre de la competición.
  final String name;

  /// Identificador del torneo asociado.
  final String? tournamentId;

  /// Tipo de competición.
  final String? type;

  /// Convierte un mapa JSON a una entidad [Competition].
  factory Competition.fromJson(Map<String, dynamic> json) {
    return Competition(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      tournamentId: json['tournamentId']?.toString(),
      type: json['type']?.toString(),
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'tournamentId': tournamentId,
      'type': type,
    };
  }

  @override
  List<Object?> get props => [id, name, tournamentId, type];
}
