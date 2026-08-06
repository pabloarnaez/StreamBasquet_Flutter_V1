import 'package:flutter_test/flutter_test.dart';

import 'package:stream_basquet/features/audit/domain/entities/audit_entry.dart';

void main() {
  group('AuditEntry', () {
    test('crea una entrada con valores requeridos', () {
      final entry = AuditEntry(
        id: '1',
        organizationId: 'org-1',
        action: 'match.created',
        resourceType: 'match',
      );

      expect(entry.id, '1');
      expect(entry.organizationId, 'org-1');
      expect(entry.action, 'match.created');
      expect(entry.resourceType, 'match');
      expect(entry.details, isEmpty);
      expect(entry.createdAt, isNotNull);
    });

    test('fromJson y toJson son consistentes', () {
      final entry = AuditEntry(
        id: '1',
        organizationId: 'org-1',
        userId: 'user-1',
        action: 'match.cancelled',
        resourceType: 'match',
        resourceId: 'match-1',
        details: const {'reason': 'Weather'},
        ipAddress: '192.168.1.1',
        userAgent: 'TestAgent',
      );

      final json = entry.toJson();
      final restored = AuditEntry.fromJson(json);

      expect(restored.id, entry.id);
      expect(restored.organizationId, entry.organizationId);
      expect(restored.userId, entry.userId);
      expect(restored.action, entry.action);
      expect(restored.resourceType, entry.resourceType);
      expect(restored.resourceId, entry.resourceId);
      expect(restored.details['reason'], 'Weather');
      expect(restored.ipAddress, entry.ipAddress);
      expect(restored.userAgent, entry.userAgent);
    });

    test('equatable funciona correctamente', () {
      final createdAt = DateTime(2026, 8, 3);
      final a = AuditEntry(
        id: '1',
        organizationId: 'org-1',
        action: 'test',
        resourceType: 'test',
        createdAt: createdAt,
      );
      final b = AuditEntry(
        id: '1',
        organizationId: 'org-1',
        action: 'test',
        resourceType: 'test',
        createdAt: createdAt,
      );

      expect(a, equals(b));
    });
  });
}
