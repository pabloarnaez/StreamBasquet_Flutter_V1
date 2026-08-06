import 'package:equatable/equatable.dart';

import '../enums/permission_action.dart';

/// Permiso del catálogo central de autorización.
class Permission extends Equatable {
  const Permission({
    required this.code,
    required this.action,
    required this.resource,
    required this.description,
  });

  /// Código único del permiso (ej. `club.update`).
  final String code;

  /// Acción sobre el recurso.
  final PermissionAction action;

  /// Recurso sobre el que opera (ej. `club`, `match`).
  final String resource;

  /// Descripción legible.
  final String description;

  @override
  List<Object?> get props => [code, action, resource, description];
}
