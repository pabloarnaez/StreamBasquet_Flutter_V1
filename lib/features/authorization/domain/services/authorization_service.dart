import '../catalog/authorization_matrix.dart';
import '../catalog/role_catalog.dart';
import '../enums/membership_status.dart';

/// Condiciones contextuales evaluadas por el servicio de autorización.
class AuthorizationContext {
  const AuthorizationContext({
    this.isUserActive = true,
    this.membershipStatus = MembershipStatus.active,
    this.organizationId,
    this.activeOrganizationId,
  });

  /// Indica si la cuenta del usuario está activa.
  final bool isUserActive;

  /// Estado de la membresía en la organización del recurso.
  final MembershipStatus membershipStatus;

  /// Organización dueña del recurso solicitado (si aplica).
  final String? organizationId;

  /// Organización activa del usuario (contexto de la sesión).
  final String? activeOrganizationId;
}

/// Servicio de autorización con política deny-by-default.
///
/// - Niega por defecto: solo se permite lo otorgado explícitamente.
/// - Niega usuarios inactivos y membresías no activas.
/// - Valida coherencia de organización cuando ambos IDs están presentes.
/// - Deduplica roleCodes y permissionCodes.
/// - `super_admin` NO se verifica aquí: el bypass de acceso total se decide en
///   los guards del router, no en la matriz.
class AuthorizationService {
  const AuthorizationService({required this.matrix});

  final AuthorizationMatrix matrix;

  /// Determina si un conjunto de roles puede realizar [permissionCode].
  bool can({
    required Iterable<String> roleCodes,
    required String permissionCode,
    AuthorizationContext context = const AuthorizationContext(),
  }) {
    if (!context.isUserActive) return false;
    if (context.membershipStatus != MembershipStatus.active) return false;
    if (context.organizationId != null &&
        context.activeOrganizationId != null &&
        context.organizationId != context.activeOrganizationId) {
      return false;
    }

    final dedupedRoles = roleCodes.toSet();
    final permissions = matrix.permissionsForRoles(dedupedRoles);
    return permissions.contains(permissionCode);
  }

  /// Indica si [roleCodes] incluye al menos uno de [expectedRoles].
  bool hasAnyRole({
    required Iterable<String> roleCodes,
    required Iterable<String> expectedRoles,
  }) {
    return roleCodes.toSet().intersection(expectedRoles.toSet()).isNotEmpty;
  }

  /// Indica si [roleCodes] incluye `super_admin`.
  bool isSuperAdmin(Iterable<String> roleCodes) {
    return roleCodes.contains(SystemRoleCode.superAdmin);
  }

  /// Permisos efectivos de [roleCodes] (deduplicados).
  Set<String> permissionsForRoles(Iterable<String> roleCodes) {
    return matrix.permissionsForRoles(roleCodes.toSet());
  }
}
