import '../../domain/entities/role.dart';
import '../../domain/repositories/role_repository.dart';
import '../datasources/memory/memory_role_datasource.dart';

/// Implementación de [RoleRepository] sobre el datasource en memoria.
class RoleRepositoryImpl implements RoleRepository {
  RoleRepositoryImpl(this._datasource);

  final MemoryRoleDatasource _datasource;

  @override
  Future<List<Role>> getAll({String? organizationId}) async {
    return _datasource.getAll(organizationId: organizationId).toList();
  }

  @override
  Future<Role?> getByCode(String code) async {
    return _datasource.getByCode(code);
  }

  @override
  Future<Role> save(Role role) async {
    _datasource.save(role);
    return role;
  }
}
