class ControlTableException implements Exception {
  const ControlTableException(this.message);

  final String message;

  @override
  String toString() => message;
}
