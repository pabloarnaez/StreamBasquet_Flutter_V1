import 'dart:collection';

import '../../../domain/entities/audit_entry.dart';

class MemoryAuditDatasource {
  final List<AuditEntry> _entries = [];

  void record(AuditEntry entry) {
    _entries.add(entry);
  }

  UnmodifiableListView<AuditEntry> getByOrganization(String organizationId) {
    return UnmodifiableListView(
      _entries.where((e) => e.organizationId == organizationId).toList(),
    );
  }

  UnmodifiableListView<AuditEntry> getByAction(String action) {
    return UnmodifiableListView(
      _entries.where((e) => e.action == action).toList(),
    );
  }

  UnmodifiableListView<AuditEntry> getAll() =>
      UnmodifiableListView(List.unmodifiable(_entries));
}
