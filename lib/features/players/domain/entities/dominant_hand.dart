enum DominantHand {
  derecha('Derecha'),
  izquierda('Izquierda'),
  ambidiestro('Ambidiestro');

  final String displayName;
  const DominantHand(this.displayName);

  static DominantHand? fromString(String? value) {
    if (value == null) return null;
    return DominantHand.values.firstWhere(
      (h) => h.name == value || h.displayName == value,
      orElse: () => DominantHand.derecha,
    );
  }
}
