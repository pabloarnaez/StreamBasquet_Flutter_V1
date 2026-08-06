import '../../domain/entities/permission.dart';
import '../../domain/repositories/permission_repository.dart';
import '../datasources/memory/memory_permission_datasource.dart';

/// Implementación de [PermissionRepository] sobre el datasource en memoria.
class PermissionRepositoryImpl implements PermissionRepository {
  PermissionRepositoryImpl(this._datasource);

  final MemoryPermissionDatasource _datasource;

  @override
  Future<List<Permission>> getAll() async => _datasource.getAll().toList();

  @override
  Future<Permission?> getByCode(String code) async {
    return _datasource.getByCode(code);
  }
}
