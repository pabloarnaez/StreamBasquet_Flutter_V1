import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

/// Entidad de torneo del dominio.
class Tournament extends Equatable {
  /// Crea una entidad de torneo inmutable.
  Tournament({
    required this.id,
    required String organizationId,
    required this.name,
    this.startDate,
    this.endDate,
    this.seasonId,
  }) : organizationId = requireOrganizationId(organizationId);

  /// Identificador único del torneo.
  final String id;

  /// Organización propietaria (tenant) del torneo.
  final String organizationId;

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
      organizationId: organizationIdFromJson(json),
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
      'organizationId': organizationId,
      'name': name,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'seasonId': seasonId,
    };
  }

  @override
  List<Object?> get props => [
    id,
    organizationId,
    name,
    startDate,
    endDate,
    seasonId,
  ];
}
