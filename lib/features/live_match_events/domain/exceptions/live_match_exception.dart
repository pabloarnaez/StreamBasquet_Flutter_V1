class LiveMatchException implements Exception {
  const LiveMatchException(this.message);
  final String message;
  @override
  String toString() => message;
}

class LiveMatchSequenceGapException extends LiveMatchException {
  const LiveMatchSequenceGapException({
    required this.expected,
    required this.received,
  }) : super('Falta la secuencia $expected; se recibió $received.');
  final int expected;
  final int received;
}

class LiveMatchDuplicateSourceException extends LiveMatchException {
  const LiveMatchDuplicateSourceException(this.sourceEventId)
    : super('El evento fuente $sourceEventId está duplicado.');

  final String sourceEventId;
}
