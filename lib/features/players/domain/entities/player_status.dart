enum PlayerStatus {
  activo('Activo'),
  inactivo('Inactivo'),
  suspendido('Suspendido'),
  lesionado('Lesionado');

  final String displayName;
  const PlayerStatus(this.displayName);

  static PlayerStatus fromString(String? value) {
    if (value == null) return PlayerStatus.activo;
    return PlayerStatus.values.firstWhere(
      (s) => s.name == value || s.displayName == value,
      orElse: () => PlayerStatus.activo,
    );
  }
}
