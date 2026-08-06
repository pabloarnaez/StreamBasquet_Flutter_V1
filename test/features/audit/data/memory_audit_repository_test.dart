import 'package:flutter_test/flutter_test.dart';
import 'package:stream_basquet/features/audit/data/datasources/memory/memory_audit_datasource.dart';
import 'package:stream_basquet/features/audit/data/repositories/memory/memory_audit_repository.dart';
import 'package:stream_basquet/features/audit/domain/entities/audit_entry.dart';

void main() {
  test('filtra acciÃ³n por tenant y rechaza tenant vacÃ­o', () async {
    final repository = MemoryAuditRepository(MemoryAuditDatasource());
    await repository.record(
      AuditEntry(
        id: 'a',
        organizationId: 'org-a',
        action: 'denied',
        resourceType: 'match',
      ),
    );
    await repository.record(
      AuditEntry(
        id: 'b',
        organizationId: 'org-b',
        action: 'denied',
        resourceType: 'match',
      ),
    );

    expect(await repository.getByAction('org-a', 'denied'), hasLength(1));
    expect(await repository.getByOrganization('org-b'), hasLength(1));
    await expectLater(repository.getByOrganization(''), throwsArgumentError);
  });
}
