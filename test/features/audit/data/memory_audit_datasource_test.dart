import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/audit/domain/entities/audit_entry.dart';
import 'package:stream_basquet/features/audit/data/datasources/memory/memory_audit_datasource.dart';

void main() {
  group('MemoryAuditDatasource', () {
    late MemoryAuditDatasource datasource;

    setUp(() {
      datasource = MemoryAuditDatasource();
    });

    test('record agrega una entrada', () {
      datasource.record(
        AuditEntry(
          id: '1',
          organizationId: 'org-1',
          action: 'test',
          resourceType: 'test',
        ),
      );

      expect(datasource.getByOrganization('org-1').length, 1);
    });

    test('getByOrganization filtra por organización', () {
      datasource.record(
        AuditEntry(
          id: '1',
          organizationId: 'org-1',
          action: 'a',
          resourceType: 't',
        ),
      );
      datasource.record(
        AuditEntry(
          id: '2',
          organizationId: 'org-2',
          action: 'b',
          resourceType: 't',
        ),
      );

      expect(datasource.getByOrganization('org-1').length, 1);
      expect(datasource.getByOrganization('org-2').length, 1);
      expect(datasource.getByOrganization('org-3').length, 0);
    });

    test('getByAction filtra por acción', () {
      datasource.record(
        AuditEntry(
          id: '1',
          organizationId: 'org-1',
          action: 'create',
          resourceType: 't',
        ),
      );
      datasource.record(
        AuditEntry(
          id: '2',
          organizationId: 'org-1',
          action: 'delete',
          resourceType: 't',
        ),
      );

      expect(datasource.getByAction('org-1', 'create').length, 1);
      expect(datasource.getByAction('org-1', 'delete').length, 1);
      expect(datasource.getByAction('org-1', 'update').length, 0);
    });
  });
}
