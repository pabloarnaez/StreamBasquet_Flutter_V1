abstract interface class ClockSource {
  DateTime now();
}

class SystemClockSource implements ClockSource {
  const SystemClockSource();

  @override
  DateTime now() => DateTime.now();
}
