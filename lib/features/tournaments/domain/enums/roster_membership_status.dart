enum RosterMembershipStatus {
  active,
  inactive,
  suspended,
  released;

  String get displayName {
    switch (this) {
      case RosterMembershipStatus.active:
        return 'Activo';
      case RosterMembershipStatus.inactive:
        return 'Inactivo';
      case RosterMembershipStatus.suspended:
        return 'Suspendido';
      case RosterMembershipStatus.released:
        return 'Dado de baja';
    }
  }

  factory RosterMembershipStatus.fromString(String? value) {
    return RosterMembershipStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RosterMembershipStatus.active,
    );
  }
}
