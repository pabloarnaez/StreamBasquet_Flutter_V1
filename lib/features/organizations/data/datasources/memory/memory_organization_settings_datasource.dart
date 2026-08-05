import '../../../domain/entities/organization_settings.dart';
import '../../../../../core/errors/tenant_exception.dart';

/// Datasource en memoria de la configuración de organizaciones.
class MemoryOrganizationSettingsDatasource {
  final Map<String, OrganizationSettings> _settingsByOrganization = {};

  OrganizationSettings? getByOrganization(String organizationId) {
    requireOrganizationId(organizationId);
    return _settingsByOrganization[organizationId];
  }

  OrganizationSettings save(
    String organizationId,
    OrganizationSettings settings,
  ) {
    requireOrganizationId(organizationId);
    if (settings.organizationId != organizationId) throw const TenantMismatch();
    _settingsByOrganization[organizationId] = settings;
    return settings;
  }

  void seed(List<OrganizationSettings> settingsList) {
    for (final settings in settingsList) {
      if (!_settingsByOrganization.containsKey(settings.organizationId)) {
        _settingsByOrganization[settings.organizationId] = settings;
      }
    }
  }

  void clear() => _settingsByOrganization.clear();

  Map<String, OrganizationSettings> snapshot() =>
      Map.of(_settingsByOrganization);

  void restore(Map<String, OrganizationSettings> snapshot) {
    _settingsByOrganization
      ..clear()
      ..addAll(snapshot);
  }
}
