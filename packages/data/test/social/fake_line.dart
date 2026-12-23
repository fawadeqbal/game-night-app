import 'dart:async';
import 'dart:convert';

import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// The live server, as far as the channel of who is online needs it.
final class FakeLine {
  /// Refuses whoever joins, as for an expired sign-in.
  bool refuses = false;

  /// Lets phones join but never says who is there.
  bool isSilent = false;

  /// How long closing a connection takes.
  Duration closing = Duration.zero;

  int joins = 0;

  /// What the phone said it does, in order.
  final said = <String>[];

  _Socket? _socket;
  Object? _joinRef;

  WebSocketChannel connect(String url, Map<String, String> headers) =>
      _socket = _Socket(this);

  void _send(Object? ref, String event, Object payload, {Object? topic}) =>
      _socket!.fromServer.add(
        jsonEncode([_joinRef, ref, topic ?? 'realtime:online', event, payload]),
      );

  void _onMessage(String text) {
    final [joinRef, ref, topic, event, payload as Map] =
        jsonDecode(text) as List;
    void reply(String status) => _send(ref, 'phx_reply', {
      'status': status,
      'response': <String, Object?>{},
    }, topic: topic);

    switch (event) {
      case 'phx_join':
        joins++;
        _joinRef = joinRef;
        if (refuses) return reply('error');
        reply('ok');
        if (!isSilent) {
          _send(null, 'presence_state', {
            'sara': {
              'metas': [
                {'phx_ref': 'r$joins', 'at': 1, 's': 'menu'},
              ],
            },
          });
        }
      case 'presence':
        said.add((payload['payload'] as Map)['s'] as String);
        reply('ok');
      default:
        reply('ok');
    }
  }

  /// Closes the channel but not the connection, as the server does with a
  /// phone that says too much.
  void closeChannel() {
    _send(null, 'system', {'status': 'error', 'message': 'Too much'});
    _send(_joinRef, 'phx_close', <String, Object?>{});
  }

  /// The connection drops.
  void drop() => unawaited(_socket!.fromServer.close());
}

final class _Socket extends StreamChannelMixin<dynamic>
    implements WebSocketChannel {
  _Socket(this._line);

  final FakeLine _line;
  // ignore: close_sinks, closed when the connection is.
  final fromServer = StreamController<dynamic>();

  @override
  Future<void> get ready async {}

  @override
  Stream<dynamic> get stream => fromServer.stream;

  @override
  // ignore: close_sinks, the library closes it.
  late final WebSocketSink sink = _Sink(this);

  @override
  int? get closeCode => null;

  @override
  String? get closeReason => null;

  @override
  String? get protocol => null;
}

final class _Sink implements WebSocketSink {
  _Sink(this._socket);

  final _Socket _socket;

  @override
  void add(dynamic data) => _socket._line._onMessage(data as String);

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<dynamic> stream) => stream.forEach(add);

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {
    await Future<void>.delayed(_socket._line.closing);
    unawaited(_socket.fromServer.close());
  }

  @override
  Future<void> get done => _socket.fromServer.done;
}
