import '../entities/organization.dart';
import '../entities/organization_settings.dart';
import '../enums/organization_access_status.dart';

/// Resultado de evaluación del contexto de un usuario frente a una
/// organización.
class TenantAccessDecision {
  const TenantAccessDecision({required this.accessStatus, this.reason});

  final OrganizationAccessStatus accessStatus;
  final String? reason;

  bool get isGranted => accessStatus == OrganizationAccessStatus.active;

  bool get requiresSelection =>
      accessStatus == OrganizationAccessStatus.selectionRequired;

  bool get requiresCreation =>
      accessStatus == OrganizationAccessStatus.noOrganizations;
}

/// Reglas centrales de aislamiento multi-tenant.
///
/// Determina el estado de acceso de un usuario y valida que las operaciones
/// no crucen el límite del tenant activo.
class CrossTenantRules {
  const CrossTenantRules();

  /// Evalúa el acceso de [userId] a una organización concreta.
  TenantAccessDecision evaluateAccess({
    required String organizationId,
    required Organization organization,
    required bool isMember,
  }) {
    if (organization.isArchived) {
      return const TenantAccessDecision(
        accessStatus: OrganizationAccessStatus.organizationArchived,
        reason: 'La organización está archivada',
      );
    }
    if (!isMember) {
      return const TenantAccessDecision(
        accessStatus: OrganizationAccessStatus.accessDenied,
        reason: 'No pertenecés a esta organización',
      );
    }
    return const TenantAccessDecision(
      accessStatus: OrganizationAccessStatus.active,
    );
  }

  /// Verifica que [entityOrganizationId] pertenezca al [activeOrganizationId].
  ///
  /// Evita que una operación acceda o modifique datos de otro tenant.
  bool isOwnedByActiveTenant({
    required String entityOrganizationId,
    required String? activeOrganizationId,
  }) {
    return activeOrganizationId != null &&
        entityOrganizationId == activeOrganizationId;
  }

  /// Lanza un error si la entidad no pertenece al tenant activo.
  void ensureOwnedByActiveTenant({
    required String entityOrganizationId,
    required String? activeOrganizationId,
    required String entityLabel,
  }) {
    if (!isOwnedByActiveTenant(
      entityOrganizationId: entityOrganizationId,
      activeOrganizationId: activeOrganizationId,
    )) {
      throw StateError(
        '$entityLabel no pertenece a la organización activa. '
        'Acceso cross-tenant denegado.',
      );
    }
  }

  /// Valida que los settings no cambien de organización (anti-migración).
  void ensureSettingsTenantStable({
    required OrganizationSettings? existing,
    required OrganizationSettings updated,
  }) {
    if (existing != null && existing.organizationId != updated.organizationId) {
      throw StateError(
        'No se puede mover la configuración a otra organización.',
      );
    }
  }

  /// Devuelve las organizaciones accesibles para [organizationIds].
  List<Organization> filterAccessible({
    required Iterable<Organization> all,
    required Set<String> organizationIds,
  }) {
    return all.where((o) => organizationIds.contains(o.id)).toList();
  }
}
