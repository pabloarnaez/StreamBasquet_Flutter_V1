enum RosterStatus {
  draft,
  active,
  closed,
  archived;

  String get displayName {
    switch (this) {
      case RosterStatus.draft:
        return 'Borrador';
      case RosterStatus.active:
        return 'Activo';
      case RosterStatus.closed:
        return 'Cerrado';
      case RosterStatus.archived:
        return 'Archivado';
    }
  }

  factory RosterStatus.fromString(String? value) {
    return RosterStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RosterStatus.draft,
    );
  }
}
