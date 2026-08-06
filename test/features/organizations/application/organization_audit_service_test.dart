import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/audit/data/datasources/memory/memory_audit_datasource.dart';
import 'package:stream_basquet/features/organizations/application/services/organization_audit_service.dart';

void main() {
  test('crossTenantAccessDenied conserva contexto y elimina secretos', () {
    final datasource = MemoryAuditDatasource();
    final timestamp = DateTime.utc(2026, 8, 5, 12);
    final service = OrganizationAuditService(datasource, now: () => timestamp);
    final metadata = <String, dynamic>{
      'path': '/matches/1',
      'token': 'top-secret',
      'nested': <String, dynamic>{
        'authorization': 'Bearer secret',
        'reason': 'tenant mismatch',
      },
    };

    service.record(
      event: OrganizationAuditEvent.crossTenantAccessDenied,
      actorId: 'user-1',
      organizationId: 'org-a',
      resourceType: 'match',
      resourceId: 'match-1',
      metadata: metadata,
    );
    metadata['path'] = 'mutated';

    final entry =
        datasource
            .getByAction(
              'org-a',
              OrganizationAuditEvent.crossTenantAccessDenied,
            )
            .single;
    expect(entry.userId, 'user-1');
    expect(entry.resourceId, 'match-1');
    expect(entry.createdAt, timestamp);
    expect(entry.details['path'], '/matches/1');
    expect(entry.details, isNot(contains('token')));
    expect(entry.details['nested'], isNot(contains('authorization')));
  });

  test('catÃ¡logo incluye todos los eventos operativos requeridos', () {
    expect({
      OrganizationAuditEvent.organizationCreated,
      OrganizationAuditEvent.organizationUpdated,
      OrganizationAuditEvent.organizationArchived,
      OrganizationAuditEvent.organizationRestored,
      OrganizationAuditEvent.organizationSelected,
      OrganizationAuditEvent.organizationSwitchFailed,
      OrganizationAuditEvent.membershipCreated,
      OrganizationAuditEvent.membershipAccepted,
      OrganizationAuditEvent.membershipDisabled,
      OrganizationAuditEvent.membershipRolesUpdated,
      OrganizationAuditEvent.settingsUpdated,
      OrganizationAuditEvent.brandingUpdated,
      OrganizationAuditEvent.moduleEnabled,
      OrganizationAuditEvent.moduleDisabled,
      OrganizationAuditEvent.crossTenantAccessDenied,
      OrganizationAuditEvent.tenantContextCleared,
    }, hasLength(16));
  });
}
