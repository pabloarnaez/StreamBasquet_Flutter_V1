import 'dart:collection';

import '../../../domain/catalog/permission_catalog.dart';
import '../../../domain/entities/permission.dart';

/// Datasource en memoria del catálogo de permisos.
class MemoryPermissionDatasource {
  MemoryPermissionDatasource({List<Permission>? permissions})
    : _permissions = permissions ?? PermissionCatalog.all;

  final List<Permission> _permissions;

  UnmodifiableListView<Permission> getAll() =>
      UnmodifiableListView(List.of(_permissions));

  Permission? getByCode(String code) {
    for (final permission in _permissions) {
      if (permission.code == code) return permission;
    }
    return null;
  }
}
