/// The time, from one place, so tests and reference shots can fix it.
///
/// Code never calls `DateTime.now()` directly; it asks a [Clock].
abstract interface class Clock {
  DateTime now();
}

/// The device clock.
final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// A clock that only moves when told to, for tests.
final class FixedClock implements Clock {
  FixedClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  /// Moves the clock forward by [by].
  void advance(Duration by) => _now = _now.add(by);
}
