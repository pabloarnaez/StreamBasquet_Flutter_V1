import '../../../domain/entities/organization_settings.dart';

/// Datasource en memoria de la configuración de organizaciones.
class MemoryOrganizationSettingsDatasource {
  final Map<String, OrganizationSettings> _settingsByOrganization = {};

  OrganizationSettings? getByOrganization(String organizationId) {
    return _settingsByOrganization[organizationId];
  }

  OrganizationSettings save(OrganizationSettings settings) {
    _settingsByOrganization[settings.organizationId] = settings;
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
