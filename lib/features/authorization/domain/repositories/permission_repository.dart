import '../entities/permission.dart';

/// Contrato de repositorio de permisos.
abstract interface class PermissionRepository {
  /// Devuelve el catálogo completo de permisos.
  Future<List<Permission>> getAll();

  /// Busca un permiso por código.
  Future<Permission?> getByCode(String code);
}
