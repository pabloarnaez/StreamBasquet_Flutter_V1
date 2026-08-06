import '../entities/role.dart';

/// Códigos de los roles de sistema.
class SystemRoleCode {
  SystemRoleCode._();

  static const String superAdmin = 'super_admin';
  static const String organizationAdmin = 'organization_admin';
  static const String competitionAdmin = 'competition_admin';
  static const String clubAdmin = 'club_admin';
  static const String coach = 'coach';
  static const String tableOfficial = 'table_official';
  static const String statistician = 'statistician';
  static const String viewer = 'viewer';

  static const Set<String> all = {
    superAdmin,
    organizationAdmin,
    competitionAdmin,
    clubAdmin,
    coach,
    tableOfficial,
    statistician,
    viewer,
  };
}

/// Catálogo de roles de sistema.
///
/// `super_admin` posee acceso total; los checks de permisos de otros roles
/// nunca verifican `super_admin` (el bypass se decide en los guards).
class RoleCatalog {
  RoleCatalog._();

  static const Role superAdmin = Role(
    id: 'role-super-admin',
    code: SystemRoleCode.superAdmin,
    name: 'Super Administrador',
    description: 'Acceso total al sistema (multi-organización).',
    isSystem: true,
  );

  static const Role organizationAdmin = Role(
    id: 'role-organization-admin',
    code: SystemRoleCode.organizationAdmin,
    name: 'Administrador de Organización',
    description: 'Gestiona la organización y sus accesos.',
    isSystem: true,
  );

  static const Role competitionAdmin = Role(
    id: 'role-competition-admin',
    code: SystemRoleCode.competitionAdmin,
    name: 'Administrador de Competición',
    description: 'Gestiona temporadas, partidos y convocatorias.',
    isSystem: true,
  );

  static const Role clubAdmin = Role(
    id: 'role-club-admin',
    code: SystemRoleCode.clubAdmin,
    name: 'Administrador de Club',
    description: 'Gestiona clubes, equipos, jugadores y planteles.',
    isSystem: true,
  );

  static const Role coach = Role(
    id: 'role-coach',
    code: SystemRoleCode.coach,
    name: 'Entrenador',
    description: 'Gestiona planteles y convocatorias del equipo.',
    isSystem: true,
  );

  static const Role tableOfficial = Role(
    id: 'role-table-official',
    code: SystemRoleCode.tableOfficial,
    name: 'Oficial de Mesa',
    description: 'Opera la mesa de control durante los partidos.',
    isSystem: true,
  );

  static const Role statistician = Role(
    id: 'role-statistician',
    code: SystemRoleCode.statistician,
    name: 'Estadístico',
    description: 'Registra eventos y estadísticas en vivo.',
    isSystem: true,
  );

  static const Role viewer = Role(
    id: 'role-viewer',
    code: SystemRoleCode.viewer,
    name: 'Espectador',
    description: 'Acceso de solo lectura.',
    isSystem: true,
  );

  static const List<Role> all = [
    superAdmin,
    organizationAdmin,
    competitionAdmin,
    clubAdmin,
    coach,
    tableOfficial,
    statistician,
    viewer,
  ];

  /// Busca un rol de sistema por código.
  static Role? byCode(String code) {
    for (final role in all) {
      if (role.code == code) return role;
    }
    return null;
  }

  static bool isSystemRole(String code) => byCode(code) != null;
}
