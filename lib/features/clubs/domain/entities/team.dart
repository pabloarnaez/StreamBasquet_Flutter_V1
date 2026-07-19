import 'package:equatable/equatable.dart';

/// Entidad de equipo del dominio.
class Team extends Equatable {
  /// Crea una entidad de equipo inmutable.
  const Team({
    required this.id,
    required this.name,
    this.clubId,
    this.logoUrl,
    this.shortName,
  });

  /// Identificador único del equipo.
  final String id;

  /// Nombre del equipo.
  final String name;

  /// Identificador del club asociado.
  final String? clubId;

  /// URL del logo del equipo.
  final String? logoUrl;

  /// Nombre corto del equipo.
  final String? shortName;

  /// Convierte un mapa JSON a una entidad [Team].
  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      clubId: json['clubId']?.toString(),
      logoUrl: json['logoUrl']?.toString(),
      shortName: json['shortName']?.toString(),
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'clubId': clubId,
      'logoUrl': logoUrl,
      'shortName': shortName,
    };
  }

  @override
  List<Object?> get props => [id, name, clubId, logoUrl, shortName];
}
