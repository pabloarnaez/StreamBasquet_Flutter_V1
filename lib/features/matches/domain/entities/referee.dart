import 'package:equatable/equatable.dart';

/// Entidad de árbitro del dominio.
class Referee extends Equatable {
  /// Crea una entidad de árbitro inmutable.
  const Referee({
    required this.id,
    required this.fullName,
    this.country,
  });

  /// Identificador único del árbitro.
  final String id;

  /// Nombre completo del árbitro.
  final String fullName;

  /// País del árbitro.
  final String? country;

  /// Convierte un mapa JSON a una entidad [Referee].
  factory Referee.fromJson(Map<String, dynamic> json) {
    return Referee(
      id: json['id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      country: json['country']?.toString(),
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'country': country,
    };
  }

  @override
  List<Object?> get props => [id, fullName, country];
}
