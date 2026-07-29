import 'package:equatable/equatable.dart';

/// Entidad de venue del dominio.
class Venue extends Equatable {
  /// Crea una entidad de venue inmutable.
  const Venue({
    required this.id,
    required this.name,
    this.city,
    this.country,
    this.capacity,
  });

  /// Identificador único del venue.
  final String id;

  /// Nombre del venue.
  final String name;

  /// Ciudad del venue.
  final String? city;

  /// País del venue.
  final String? country;

  /// Capacidad del venue.
  final int? capacity;

  /// Convierte un mapa JSON a una entidad [Venue].
  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      city: json['city']?.toString(),
      country: json['country']?.toString(),
      capacity:
          json['capacity'] != null
              ? int.tryParse(json['capacity'].toString())
              : null,
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'country': country,
      'capacity': capacity,
    };
  }

  @override
  List<Object?> get props => [id, name, city, country, capacity];
}
