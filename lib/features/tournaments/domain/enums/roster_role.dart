enum RosterRole {
  player,
  captain,
  coach,
  assistantCoach,
  delegate,
  medicalStaff;

  String get displayName {
    switch (this) {
      case RosterRole.player:
        return 'Jugador';
      case RosterRole.captain:
        return 'Capitán';
      case RosterRole.coach:
        return 'Entrenador';
      case RosterRole.assistantCoach:
        return 'Asistente';
      case RosterRole.delegate:
        return 'Delegado';
      case RosterRole.medicalStaff:
        return 'Staff Médico';
    }
  }

  factory RosterRole.fromString(String? value) {
    return RosterRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => RosterRole.player,
    );
  }
}
