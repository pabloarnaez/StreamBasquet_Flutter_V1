enum PlayerPosition {
  base('Base'),
  escolta('Escolta'),
  alero('Alero'),
  alaPivot('Ala-Pívot'),
  pivot('Pívot');

  final String displayName;
  const PlayerPosition(this.displayName);

  static PlayerPosition? fromString(String? value) {
    if (value == null) return null;
    return PlayerPosition.values.firstWhere(
      (p) => p.name == value || p.displayName == value,
      orElse:
          () => PlayerPosition.values.firstWhere(
            (p) => p.name.toLowerCase() == value.toLowerCase(),
            orElse: () => PlayerPosition.base,
          ),
    );
  }
}
