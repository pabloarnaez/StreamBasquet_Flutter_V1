import 'package:equatable/equatable.dart';

/// Entidad de jugador del dominio.
class Player extends Equatable {
  /// Crea una entidad de jugador inmutable.
  const Player({
    required this.id,
    required this.fullName,
    this.number,
    this.position,
    this.teamId,
    this.photoUrl,
  });

  /// Identificador único del jugador.
  final String id;

  /// Nombre completo del jugador.
  final String fullName;

  /// Número de camiseta.
  final int? number;

  /// Posición del jugador.
  final String? position;

  /// Identificador del equipo asociado.
  final String? teamId;

  /// URL de la fotografía.
  final String? photoUrl;

  /// Convierte un mapa JSON a una entidad [Player].
  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      number:
          json['number'] != null
              ? int.tryParse(json['number'].toString())
              : null,
      position: json['position']?.toString(),
      teamId: json['teamId']?.toString(),
      photoUrl: json['photoUrl']?.toString(),
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'number': number,
      'position': position,
      'teamId': teamId,
      'photoUrl': photoUrl,
    };
  }

  @override
  List<Object?> get props => [id, fullName, number, position, teamId, photoUrl];
}
