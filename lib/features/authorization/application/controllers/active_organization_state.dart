import 'package:equatable/equatable.dart';

import '../../../organizations/domain/entities/organization.dart';
import '../../../organizations/domain/entities/organization_settings.dart';
import '../../../organizations/domain/enums/organization_access_status.dart';
import '../../domain/entities/organization_membership.dart';
import '../../domain/entities/role.dart';

/// Estado del contexto de organización activa del usuario autenticado.
///
/// Ampliado en SB-023 con el estado de acceso multi-tenant, la organización
/// activa y su configuración.
class ActiveOrganizationState extends Equatable {
  const ActiveOrganizationState({
    this.memberships = const [],
    this.activeOrganizationId,
    this.roles = const [],
    this.isLoading = false,
    this.organizations = const [],
    this.activeOrganization,
    this.activeOrganizationSettings,
    this.accessStatus = OrganizationAccessStatus.selectionRequired,
    this.error,
  });

  final List<OrganizationMembership> memberships;
  final String? activeOrganizationId;
  final List<Role> roles;
  final bool isLoading;

  /// Organizaciones a las que el usuario tiene acceso (multi-tenant).
  final List<Organization> organizations;

  /// Organización activa resuelta.
  final Organization? activeOrganization;

  /// Configuración de la organización activa.
  final OrganizationSettings? activeOrganizationSettings;

  /// Estado de acceso al contexto multi-tenant.
  final OrganizationAccessStatus accessStatus;

  /// Error de resolución del contexto, si corresponde.
  final String? error;

  OrganizationMembership? get activeMembership {
    if (activeOrganizationId == null) return null;
    for (final membership in memberships) {
      if (membership.organizationId == activeOrganizationId) return membership;
    }
    return null;
  }

  bool get hasActiveOrganization => activeOrganizationId != null;

  ActiveOrganizationState copyWith({
    List<OrganizationMembership>? memberships,
    String? activeOrganizationId,
    List<Role>? roles,
    bool? isLoading,
    List<Organization>? organizations,
    Organization? activeOrganization,
    OrganizationSettings? activeOrganizationSettings,
    OrganizationAccessStatus? accessStatus,
    String? error,
    bool clearError = false,
  }) {
    return ActiveOrganizationState(
      memberships: memberships ?? this.memberships,
      activeOrganizationId: activeOrganizationId ?? this.activeOrganizationId,
      roles: roles ?? this.roles,
      isLoading: isLoading ?? this.isLoading,
      organizations: organizations ?? this.organizations,
      activeOrganization: activeOrganization ?? this.activeOrganization,
      activeOrganizationSettings:
          activeOrganizationSettings ?? this.activeOrganizationSettings,
      accessStatus: accessStatus ?? this.accessStatus,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
    memberships,
    activeOrganizationId,
    roles,
    isLoading,
    organizations,
    activeOrganization,
    activeOrganizationSettings,
    accessStatus,
    error,
  ];
}
