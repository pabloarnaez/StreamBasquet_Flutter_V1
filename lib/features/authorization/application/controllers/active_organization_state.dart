import 'package:equatable/equatable.dart';

import '../../domain/entities/organization_membership.dart';
import '../../domain/entities/role.dart';

/// Estado del contexto de organización activa del usuario autenticado.
class ActiveOrganizationState extends Equatable {
  const ActiveOrganizationState({
    this.memberships = const [],
    this.activeOrganizationId,
    this.roles = const [],
    this.isLoading = false,
  });

  final List<OrganizationMembership> memberships;
  final String? activeOrganizationId;
  final List<Role> roles;
  final bool isLoading;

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
  }) {
    return ActiveOrganizationState(
      memberships: memberships ?? this.memberships,
      activeOrganizationId: activeOrganizationId ?? this.activeOrganizationId,
      roles: roles ?? this.roles,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
    memberships,
    activeOrganizationId,
    roles,
    isLoading,
  ];
}
