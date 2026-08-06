import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

/// Entidad de club del dominio.
class Club extends Equatable {
  /// Crea una entidad de club inmutable.
  Club({
    required this.id,
    required String organizationId,
    required this.name,
    this.shortName,
    this.logoUrl,
    this.city,
    this.country,
  }) : organizationId = requireOrganizationId(organizationId) {
    if (id.trim().isEmpty) throw ArgumentError.value(id, 'id');
  }

  /// Identificador único del club.
  final String id;

  /// Nombre del club.
  final String name;

  /// Organización (tenant) a la que pertenece el club.
  final String organizationId;

  /// Nombre corto del club.
  final String? shortName;

  /// URL del logo del club.
  final String? logoUrl;

  /// Ciudad del club.
  final String? city;

  /// País del club.
  final String? country;

  /// Convierte un mapa JSON a una entidad [Club].
  factory Club.fromJson(Map<String, dynamic> json) {
    return Club(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      shortName: json['shortName']?.toString(),
      logoUrl: json['logoUrl']?.toString(),
      city: json['city']?.toString(),
      country: json['country']?.toString(),
      organizationId: organizationIdFromJson(json),
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'shortName': shortName,
      'logoUrl': logoUrl,
      'city': city,
      'country': country,
      'organizationId': organizationId,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    shortName,
    logoUrl,
    city,
    country,
    organizationId,
  ];
}
