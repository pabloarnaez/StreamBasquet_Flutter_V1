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

  UnmodifiableListView<AuditEntry> getByAction(
    String organizationId,
    String action,
  ) {
    return UnmodifiableListView(
      _entries
          .where(
            (e) => e.organizationId == organizationId && e.action == action,
          )
          .toList(),
    );
  }

  List<AuditEntry> snapshot() => List.of(_entries);

  void restore(List<AuditEntry> snapshot) {
    _entries
      ..clear()
      ..addAll(snapshot);
  }
}
