import 'dart:async';

import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/src/nearby_protocol.dart';

/// A [NearbyLine] that notices when the other phone is gone. A phone that
/// walks away says nothing, and the line itself may take minutes to break.
final class LiveLine {
  LiveLine(this._line, {required this._onNote, required this._onBroken}) {
    _notes = _line.notes.listen(
      _hear,
      onError: (Object _) => _break(),
      onDone: _break,
    );
    _ping = Timer.periodic(
      NearbyProtocol.pingEvery,
      (_) => send(NearbyProtocol.note(NearbyProtocol.ping)),
    );
    _listen();
  }

  final NearbyLine _line;
  final void Function(NearbyNote note) _onNote;
  final void Function() _onBroken;
  late final StreamSubscription<NearbyNote> _notes;
  late final Timer _ping;
  Timer? _silence;
  bool _isOpen = true;

  bool get isOpen => _isOpen;
  bool get isOnNetwork => _line.isOnNetwork;

  void send(NearbyNote note) {
    if (_isOpen) _line.send(note);
  }

  /// Hangs up, without calling it broken.
  Future<void> close() async {
    if (!_isOpen) return;
    _isOpen = false;
    _ping.cancel();
    _silence?.cancel();
    unawaited(_notes.cancel());
    await _line.close();
  }

  void _hear(NearbyNote note) {
    if (!_isOpen) return;
    _listen();
    if (note['t'] == NearbyProtocol.ping) return;
    try {
      _onNote(note);
      // Whatever another phone may send, it can't take this one down.
    } on Object {
      _break();
    }
  }

  void _listen() {
    _silence?.cancel();
    _silence = Timer(NearbyProtocol.silence, _break);
  }

  void _break() {
    if (!_isOpen) return;
    unawaited(close());
    _onBroken();
  }
}
