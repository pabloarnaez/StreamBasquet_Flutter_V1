enum ConvocationStatus {
  draft,
  confirmed,
  locked;

  String get displayName => switch (this) {
    ConvocationStatus.draft => 'Borrador',
    ConvocationStatus.confirmed => 'Confirmada',
    ConvocationStatus.locked => 'Bloqueada',
  };
}
