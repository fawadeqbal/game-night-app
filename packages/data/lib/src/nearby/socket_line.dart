import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:gn_domain/gn_domain.dart';

/// A line over a socket: one JSON object after the other, each in a line of
/// its own.
final class SocketLine implements NearbyLine {
  SocketLine(this._socket, {this._keepsFirst = true}) {
    _socket.setOption(SocketOption.tcpNoDelay, true);
    // Writing to a phone that left fails here, a moment later.
    unawaited(_socket.done.then<void>((_) {}, onError: (_) => close()));
    _reading = _socket
        .map(_limit)
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(_read, onError: (Object _) => close(), onDone: close);
  }

  /// Far more than any room needs.
  static const _longest = 512 * 1024;

  final Socket _socket;
  final bool _keepsFirst;
  final _notes = StreamController<NearbyNote>();
  final _first = Completer<NearbyNote?>();
  late final StreamSubscription<String> _reading;
  int _length = 0;
  bool _isOpen = true;

  /// The first thing the other side says. Null when it hangs up instead.
  Future<NearbyNote?> get first => _first.future;

  @override
  bool get isOnNetwork => true;

  @override
  Stream<NearbyNote> get notes => _notes.stream;

  @override
  void send(NearbyNote note) {
    if (_isOpen) _socket.add(utf8.encode('${jsonEncode(note)}\n'));
  }

  /// Without this a phone could fill this one's memory.
  List<int> _limit(List<int> bytes) {
    final end = bytes.lastIndexOf(0x0a);
    _length = end < 0 ? _length + bytes.length : bytes.length - end - 1;
    if (_length > _longest) throw const FormatException('Line too long');
    return bytes;
  }

  void _read(String text) {
    if (!_isOpen) return;
    final NearbyNote note;
    try {
      note = (jsonDecode(text) as Map).cast();
    } on Object {
      unawaited(close());
      return;
    }
    if (!_first.isCompleted) {
      _first.complete(note);
      if (!_keepsFirst) return;
    }
    _notes.add(note);
  }

  @override
  Future<void> close() async {
    if (!_isOpen) return;
    _isOpen = false;
    if (!_first.isCompleted) _first.complete(null);
    unawaited(_notes.close());
    try {
      // What was said last still gets there.
      await _socket.flush();
      await _socket.close();
    } on Object {
      // It is gone already.
    }
    unawaited(_reading.cancel());
    _socket.destroy();
  }
}
