import 'package:equatable/equatable.dart';

/// Entidad de entrenador del dominio.
class Coach extends Equatable {
  /// Crea una entidad de entrenador inmutable.
  const Coach({
    required this.id,
    required this.fullName,
    this.teamId,
    this.country,
  });

  /// Identificador único del entrenador.
  final String id;

  /// Nombre completo del entrenador.
  final String fullName;

  /// Identificador del equipo asociado.
  final String? teamId;

  /// País del entrenador.
  final String? country;

  /// Convierte un mapa JSON a una entidad [Coach].
  factory Coach.fromJson(Map<String, dynamic> json) {
    return Coach(
      id: json['id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      teamId: json['teamId']?.toString(),
      country: json['country']?.toString(),
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'teamId': teamId,
      'country': country,
    };
  }

  @override
  List<Object?> get props => [id, fullName, teamId, country];
}
