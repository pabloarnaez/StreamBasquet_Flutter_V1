import '../../../audit/data/datasources/memory/memory_audit_datasource.dart';
import '../../../audit/domain/entities/audit_entry.dart';

abstract final class OrganizationAuditEvent {
  static const organizationCreated = 'organizationCreated';
  static const organizationUpdated = 'organizationUpdated';
  static const organizationArchived = 'organizationArchived';
  static const organizationRestored = 'organizationRestored';
  static const organizationSelected = 'organizationSelected';
  static const organizationSwitchFailed = 'organizationSwitchFailed';
  static const membershipCreated = 'membershipCreated';
  static const membershipAccepted = 'membershipAccepted';
  static const membershipDisabled = 'membershipDisabled';
  static const membershipRolesUpdated = 'membershipRolesUpdated';
  static const settingsUpdated = 'settingsUpdated';
  static const brandingUpdated = 'brandingUpdated';
  static const moduleEnabled = 'moduleEnabled';
  static const moduleDisabled = 'moduleDisabled';
  static const crossTenantAccessDenied = 'crossTenantAccessDenied';
  static const tenantContextCleared = 'tenantContextCleared';
}

class OrganizationAuditService {
  OrganizationAuditService(this.datasource, {DateTime Function()? now})
    : now = now ?? DateTime.now;

  final MemoryAuditDatasource datasource;
  final DateTime Function() now;
  int _sequence = 0;

  void record({
    required String event,
    required String actorId,
    required String organizationId,
    required String resourceType,
    String? resourceId,
    Map<String, dynamic> metadata = const {},
  }) {
    if (actorId.trim().isEmpty || organizationId.trim().isEmpty) {
      throw ArgumentError('Actor y tenant requeridos para auditorÃ­a.');
    }
    datasource.record(
      AuditEntry(
        id: 'org-audit-${++_sequence}',
        organizationId: organizationId,
        userId: actorId,
        action: event,
        resourceType: resourceType,
        resourceId: resourceId,
        details: _withoutSecrets(metadata),
        createdAt: now(),
      ),
    );
  }

  Map<String, dynamic> _withoutSecrets(Map<String, dynamic> source) {
    const forbidden = {'password', 'token', 'secret', 'authorization'};
    return {
      for (final entry in source.entries)
        if (!forbidden.contains(entry.key.toLowerCase()))
          entry.key: _sanitize(entry.value),
    };
  }

  Object? _sanitize(Object? value) => switch (value) {
    Map<String, dynamic> map => _withoutSecrets(map),
    List<dynamic> list => list.map(_sanitize).toList(growable: false),
    _ => value,
  };
}
