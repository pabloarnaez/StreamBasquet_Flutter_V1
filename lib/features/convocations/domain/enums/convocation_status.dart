enum ConvocationStatus {
  draft,
  confirmed,
  locked;

  String get displayName => switch (this) {
    ConvocationStatus.draft => 'Borrador',
    ConvocationStatus.confirmed => 'Confirmada',
    ConvocationStatus.locked => 'Bloqueada',
  };

  static ConvocationStatus fromString(String? value) =>
      ConvocationStatus.values.firstWhere(
        (status) => status.name == value,
        orElse: () => ConvocationStatus.draft,
      );
}
