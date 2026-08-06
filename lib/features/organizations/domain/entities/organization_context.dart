import '../enums/organization_access_status.dart';
import 'organization.dart';
import 'organization_settings.dart';

/// Entidad que agrupa la información del contexto multi-tenant activo.
///
/// Compuesta por la organización, su configuración y el estado de acceso
/// del usuario. Facilita el transporte de datos entre providers y páginas
/// sin exponer el estado global mutable.
class OrganizationContext {
  const OrganizationContext({
    required this.accessStatus,
    this.organization,
    this.settings,
    this.error,
  });

  final OrganizationAccessStatus accessStatus;
  final Organization? organization;
  final OrganizationSettings? settings;
  final String? error;

  bool get hasActiveOrganization => organization != null;

  OrganizationContext copyWith({
    OrganizationAccessStatus? accessStatus,
    Organization? organization,
    OrganizationSettings? settings,
    String? error,
  }) {
    return OrganizationContext(
      accessStatus: accessStatus ?? this.accessStatus,
      organization: organization ?? this.organization,
      settings: settings ?? this.settings,
      error: error ?? this.error,
    );
  }
}
