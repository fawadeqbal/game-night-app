import 'dart:async';
import 'dart:io';

import 'package:gn_data/src/nearby/local_network.dart';
import 'package:gn_data/src/nearby/socket_line.dart';
import 'package:gn_domain/gn_domain.dart';

/// A table on the local network. Whoever connects is told at once what table
/// it is, and is a guest as soon as they say something.
final class WifiStand implements NearbyStand {
  WifiStand._(this._server, this._table) {
    _knocks = _server.listen(_open, onError: (Object _) => close());
  }

  /// The same on every phone when it is free, so that a table on a hotspot is
  /// found even where the network hides the phones from each other.
  static const usualPort = 47810;
  static const _patience = Duration(seconds: 10);
  static const _mostOpen = 40;

  static Future<WifiStand> open(NearbyTable table, LocalNetwork network) async {
    final stand = WifiStand._(await _bind(), table);
    unawaited(stand._putUp(network));
    return stand;
  }

  static Future<ServerSocket> _bind() async {
    try {
      return await ServerSocket.bind(InternetAddress.anyIPv4, usualPort);
    } on SocketException {
      return ServerSocket.bind(InternetAddress.anyIPv4, 0);
    }
  }

  final ServerSocket _server;
  final _lines = StreamController<NearbyLine>();
  final _waiting = <SocketLine>{};
  late final StreamSubscription<Socket> _knocks;
  NearbyTable _table;
  Future<void> Function()? _takeDown;
  bool _isOpen = true;

  int get port => _server.port;

  @override
  Stream<NearbyLine> get lines => _lines.stream;

  /// A phone that can't put it up can still be reached as the hotspot.
  Future<void> _putUp(LocalNetwork network) async {
    try {
      final takeDown = await network.show(_table.id, port: port);
      if (_isOpen) {
        _takeDown = takeDown;
      } else {
        await takeDown();
      }
    } on Object {
      return;
    }
  }

  Future<void> _open(Socket socket) async {
    if (_waiting.length >= _mostOpen) return socket.destroy();
    final line = SocketLine(socket);
    _waiting.add(line);
    line.send(cardOf(_table));
    final first = await line.first.timeout(_patience, onTimeout: () => null);
    _waiting.remove(line);
    if (first == null || !_isOpen) return line.close();
    _lines.add(line);
  }

  /// Whoever looks asks again every few seconds.
  @override
  Future<void> show(NearbyTable table) async => _table = table;

  @override
  Future<void> close() async {
    if (!_isOpen) return;
    _isOpen = false;
    unawaited(_knocks.cancel());
    await _server.close();
    for (final line in [..._waiting]) {
      unawaited(line.close());
    }
    unawaited(_lines.close());
    await _takeDown?.call();
  }

  static NearbyNote cardOf(NearbyTable table) => {
    't': 'table',
    'id': table.id,
    'v': table.version,
    'host': table.hostName,
    'game': table.game.id,
    'players': table.players,
    'places': table.places,
    'playing': table.isPlaying,
  };

  /// Null when it isn't one, or has a game this app doesn't know.
  static NearbyTable? tableOf(NearbyNote? card) => switch (card) {
    {
      't': 'table',
      'id': final String id,
      'v': final int version,
      'host': final String host,
      'game': final String game,
      'players': final int players,
      'places': final int places,
      'playing': final bool isPlaying,
    } =>
      switch (GameKind.fromId(game)) {
        final kind? => NearbyTable(
          id: id,
          version: version,
          hostName: host,
          game: kind,
          players: players,
          places: places,
          isPlaying: isPlaying,
        ),
        null => null,
      },
    _ => null,
  };
}
