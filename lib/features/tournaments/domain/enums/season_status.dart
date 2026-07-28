enum SeasonStatus {
  draft,
  active,
  completed,
  archived;

  String get displayName {
    switch (this) {
      case SeasonStatus.draft:
        return 'Borrador';
      case SeasonStatus.active:
        return 'Activa';
      case SeasonStatus.completed:
        return 'Completada';
      case SeasonStatus.archived:
        return 'Archivada';
    }
  }

  factory SeasonStatus.fromString(String? value) {
    return SeasonStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SeasonStatus.draft,
    );
  }
}
