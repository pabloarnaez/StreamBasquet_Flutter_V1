import 'catalog.dart';

/// Matriz de autorización: asocia códigos de rol con los permisos otorgados.
///
/// Política por defecto: deny-by-default. Un rol solo puede hacer lo que la
/// matriz otorga explícitamente. `super_admin` se maneja como bypass en los
/// guards y no se enumera aquí como verificación.
class AuthorizationMatrix {
  const AuthorizationMatrix(this._permissionsByRole);

  final Map<String, Set<String>> _permissionsByRole;

  /// Permisos otorgados a un rol (copia defensiva).
  Set<String> permissionsFor(String roleCode) {
    return Set.unmodifiable(_permissionsByRole[roleCode] ?? const {});
  }

  /// Permisos otorgados a un conjunto de roles (deduplicados).
  Set<String> permissionsForRoles(Iterable<String> roleCodes) {
    final result = <String>{};
    for (final code in roleCodes) {
      result.addAll(_permissionsByRole[code] ?? const {});
    }
    return result;
  }

  /// Indica si un rol tiene un permiso específico.
  bool roleHas(String roleCode, String permissionCode) {
    return _permissionsByRole[roleCode]?.contains(permissionCode) ?? false;
  }

  /// Matriz por defecto del sistema (roles de sistema → permisos).
  static final AuthorizationMatrix system = AuthorizationMatrix({
    SystemRoleCode.superAdmin: PermissionCatalog.allCodes,
    SystemRoleCode.organizationAdmin: {
      PermissionCatalog.organizationRead,
      PermissionCatalog.organizationUpdate,
      PermissionCatalog.membershipRead,
      PermissionCatalog.membershipManage,
      PermissionCatalog.roleRead,
      PermissionCatalog.roleManage,
      PermissionCatalog.permissionRead,
      PermissionCatalog.permissionManage,
      PermissionCatalog.clubRead,
      PermissionCatalog.teamRead,
      PermissionCatalog.playerRead,
      PermissionCatalog.rosterRead,
      PermissionCatalog.seasonRead,
      PermissionCatalog.matchRead,
      PermissionCatalog.convocationRead,
      PermissionCatalog.settingsRead,
      PermissionCatalog.settingsUpdate,
      PermissionCatalog.auditRead,
      PermissionCatalog.profileRead,
      PermissionCatalog.profileUpdate,
    },
    SystemRoleCode.competitionAdmin: {
      PermissionCatalog.seasonRead,
      PermissionCatalog.seasonCreate,
      PermissionCatalog.seasonUpdate,
      PermissionCatalog.matchRead,
      PermissionCatalog.matchCreate,
      PermissionCatalog.matchUpdate,
      PermissionCatalog.convocationRead,
      PermissionCatalog.convocationManage,
      PermissionCatalog.clubRead,
      PermissionCatalog.teamRead,
      PermissionCatalog.playerRead,
      PermissionCatalog.rosterRead,
      PermissionCatalog.settingsRead,
      PermissionCatalog.profileRead,
      PermissionCatalog.profileUpdate,
    },
    SystemRoleCode.clubAdmin: {
      PermissionCatalog.clubRead,
      PermissionCatalog.clubCreate,
      PermissionCatalog.clubUpdate,
      PermissionCatalog.teamRead,
      PermissionCatalog.teamCreate,
      PermissionCatalog.teamUpdate,
      PermissionCatalog.playerRead,
      PermissionCatalog.playerCreate,
      PermissionCatalog.playerUpdate,
      PermissionCatalog.rosterRead,
      PermissionCatalog.rosterManage,
      PermissionCatalog.matchRead,
      PermissionCatalog.convocationRead,
      PermissionCatalog.convocationManage,
      PermissionCatalog.settingsRead,
      PermissionCatalog.profileRead,
      PermissionCatalog.profileUpdate,
    },
    SystemRoleCode.coach: {
      PermissionCatalog.teamRead,
      PermissionCatalog.playerRead,
      PermissionCatalog.rosterRead,
      PermissionCatalog.rosterManage,
      PermissionCatalog.matchRead,
      PermissionCatalog.convocationRead,
      PermissionCatalog.convocationManage,
      PermissionCatalog.liveMatchRead,
      PermissionCatalog.profileRead,
      PermissionCatalog.profileUpdate,
    },
    SystemRoleCode.tableOfficial: {
      PermissionCatalog.matchRead,
      PermissionCatalog.convocationRead,
      PermissionCatalog.controlTableOperate,
      PermissionCatalog.liveMatchRead,
      PermissionCatalog.liveMatchOperate,
      PermissionCatalog.profileRead,
      PermissionCatalog.profileUpdate,
    },
    SystemRoleCode.statistician: {
      PermissionCatalog.matchRead,
      PermissionCatalog.liveMatchRead,
      PermissionCatalog.liveMatchOperate,
      PermissionCatalog.profileRead,
      PermissionCatalog.profileUpdate,
    },
    SystemRoleCode.viewer: {
      PermissionCatalog.organizationRead,
      PermissionCatalog.clubRead,
      PermissionCatalog.teamRead,
      PermissionCatalog.playerRead,
      PermissionCatalog.rosterRead,
      PermissionCatalog.seasonRead,
      PermissionCatalog.matchRead,
      PermissionCatalog.convocationRead,
      PermissionCatalog.liveMatchRead,
      PermissionCatalog.profileRead,
      PermissionCatalog.profileUpdate,
    },
  });
}
