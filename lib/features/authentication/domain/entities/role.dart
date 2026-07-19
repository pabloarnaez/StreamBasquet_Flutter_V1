import 'package:equatable/equatable.dart';

/// Entidad de rol del sistema.
class Role extends Equatable {
  /// Crea una entidad de rol inmutable.
  const Role({
    required this.id,
    required this.name,
    this.description,
  });

  /// Identificador único del rol.
  final String id;

  /// Nombre del rol.
  final String name;

  /// Descripción opcional.
  final String? description;

  /// Convierte un mapa JSON a una entidad [Role].
  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
    );
  }

  /// Convierte la entidad a un mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }

  @override
  List<Object?> get props => [id, name, description];
}
