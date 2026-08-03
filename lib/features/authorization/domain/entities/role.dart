import 'package:equatable/equatable.dart';

/// Rol de sistema o de organización dentro del sistema de autorización.
class Role extends Equatable {
  const Role({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    this.isSystem = false,
    this.organizationId,
    this.permissionCodes = const {},
  });

  final String id;

  /// Código único del rol (ej. `club_admin`).
  final String code;

  /// Nombre para mostrar.
  final String name;

  final String? description;

  /// Indica si es un rol de sistema (no editable).
  final bool isSystem;

  /// Organización dueña del rol; `null` para roles de sistema globales.
  final String? organizationId;

  /// Conjunto de códigos de permiso asignados al rol.
  final Set<String> permissionCodes;

  Role copyWith({
    String? id,
    String? code,
    String? name,
    String? description,
    bool? isSystem,
    String? organizationId,
    Set<String>? permissionCodes,
  }) {
    return Role(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      description: description ?? this.description,
      isSystem: isSystem ?? this.isSystem,
      organizationId: organizationId ?? this.organizationId,
      permissionCodes: permissionCodes ?? this.permissionCodes,
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    description,
    isSystem,
    organizationId,
    permissionCodes,
  ];
}
