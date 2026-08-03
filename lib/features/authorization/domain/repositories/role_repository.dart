import '../entities/role.dart';

/// Contrato de repositorio de roles.
abstract interface class RoleRepository {
  /// Devuelve todos los roles disponibles (sistema y organización).
  Future<List<Role>> getAll({String? organizationId});

  /// Busca un rol por código.
  Future<Role?> getByCode(String code);

  /// Guarda un rol.
  Future<Role> save(Role role);
}
