import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';

/// The server's time, so a turn timer ends at the same moment on every phone,
/// even one whose clock is wrong.
final class ServerClock implements Clock {
  ServerClock(this._backend, {this._device = const SystemClock()});

  /// How long a reading is trusted.
  static const _fresh = Duration(minutes: 5);

  final Backend _backend;
  final Clock _device;
  Duration _ahead = Duration.zero;
  DateTime? _readAt;

  @override
  DateTime now() => _device.now().add(_ahead);

  /// Compares the clocks, unless that was done in the last five minutes.
  /// Without a connection the last known difference stays.
  Future<void> sync() async {
    final sent = _device.now();
    final last = _readAt;
    if (last != null && sent.difference(last).abs() < _fresh) return;
    final result = await _backend.rpc(
      'server_now',
      decode: (json) => DateTime.parse(json! as String),
    );
    if (result case Ok(:final value)) {
      final received = _device.now();
      // The answer is from about halfway through the round trip.
      final halfway = sent.add(received.difference(sent) ~/ 2);
      _ahead = value.difference(halfway);
      _readAt = received;
    }
  }
}
