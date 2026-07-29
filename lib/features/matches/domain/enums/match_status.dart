enum MatchStatus {
  draft,
  scheduled,
  postponed,
  cancelled,
  inProgress,
  completed;

  String get displayName {
    switch (this) {
      case MatchStatus.draft:
        return 'Borrador';
      case MatchStatus.scheduled:
        return 'Programado';
      case MatchStatus.postponed:
        return 'Pospuesto';
      case MatchStatus.cancelled:
        return 'Cancelado';
      case MatchStatus.inProgress:
        return 'En vivo';
      case MatchStatus.completed:
        return 'Finalizado';
    }
  }

  factory MatchStatus.fromString(String? value) {
    return MatchStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MatchStatus.draft,
    );
  }
}
