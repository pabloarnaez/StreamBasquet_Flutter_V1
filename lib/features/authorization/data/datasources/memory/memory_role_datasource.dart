import 'dart:collection';

import '../../../domain/catalog/role_catalog.dart';
import '../../../domain/entities/role.dart';

/// Datasource en memoria de roles (roles de sistema + personalizados).
class MemoryRoleDatasource {
  final List<Role> _roles = [];

  MemoryRoleDatasource({List<Role>? seedRoles}) {
    for (final role in seedRoles ?? RoleCatalog.all) {
      _add(role);
    }
  }

  void _add(Role role) {
    if (_roles.every((r) => r.code != role.code)) {
      _roles.add(role);
    }
  }

  UnmodifiableListView<Role> getAll({String? organizationId}) {
    if (organizationId == null) {
      return UnmodifiableListView(List.of(_roles));
    }
    return UnmodifiableListView(
      _roles.where(
        (r) => r.organizationId == null || r.organizationId == organizationId,
      ),
    );
  }

  Role? getByCode(String code) {
    for (final role in _roles) {
      if (role.code == code) return role;
    }
    return null;
  }

  void save(Role role) {
    final index = _roles.indexWhere((r) => r.code == role.code);
    if (index >= 0) {
      _roles[index] = role;
    } else {
      _roles.add(role);
    }
  }

  void clear() => _roles.clear();
}
