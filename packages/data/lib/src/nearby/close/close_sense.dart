/// Whether a phone is held close, from how strong its radio comes in. That
/// jumps with every movement of a hand, so one strong moment isn't enough and
/// one weak moment changes nothing.
final class CloseSense {
  /// Side by side on a table or closer.
  static const _comesClose = -56.0;

  /// When the other phone already found this one close. Two phones rarely see
  /// each other equally well, and both players should see each other.
  static const _comesCloseToo = -66.0;
  static const _goesAway = -72.0;

  /// How much each moment counts.
  static const _weight = 0.35;
  static const _moments = 3;

  /// Nothing for so long means it is gone.
  static const patience = Duration(seconds: 4);

  double? _strength;
  int _seen = 0;
  DateTime? _last;
  bool _isClose = false;

  double get strength => _strength ?? double.negativeInfinity;

  /// Whether the other phone says it has this one close.
  bool isWanted = false;

  void see(int strength, DateTime at) {
    if (isGone(at)) forget();
    _last = at;
    _seen++;
    final before = _strength;
    _strength = before == null
        ? strength.toDouble()
        : before + (strength - before) * _weight;
  }

  bool isGone(DateTime now) {
    final last = _last;
    return last == null || now.difference(last) > patience;
  }

  void forget() {
    _strength = null;
    _seen = 0;
    _last = null;
    _isClose = false;
    isWanted = false;
  }

  bool isClose(DateTime now) {
    if (isGone(now)) return _isClose = false;
    if (_seen < _moments) return _isClose;
    final limit = _isClose
        ? _goesAway
        : isWanted
        ? _comesCloseToo
        : _comesClose;
    return _isClose = strength >= limit;
  }
}
