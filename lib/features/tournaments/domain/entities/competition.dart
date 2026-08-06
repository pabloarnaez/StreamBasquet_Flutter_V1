import 'package:equatable/equatable.dart';
import '../../../../core/errors/tenant_exception.dart';

/// Entidad de competición del dominio.
class Competition extends Equatable {
  /// Crea una entidad de competición inmutable.
  Competition({
    required this.id,
    required String organizationId,
    required this.name,
    this.tournamentId,
    this.type,
  }) : organizationId = requireOrganizationId(organizationId);

  /// Identificador único.
  final String id;

  /// Organización propietaria (tenant) de la competición.
  final String organizationId;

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
      organizationId: organizationIdFromJson(json),
      name: json['name']?.toString() ?? '',
      tournamentId: json['tournamentId']?.toString(),
      type: json['type']?.toString(),
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'organizationId': organizationId,
      'name': name,
      'tournamentId': tournamentId,
      'type': type,
    };
  }

  @override
  List<Object?> get props => [id, organizationId, name, tournamentId, type];
}
