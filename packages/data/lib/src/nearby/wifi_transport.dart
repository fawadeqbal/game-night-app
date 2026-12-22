import 'dart:async';
import 'dart:io';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/nearby/local_network.dart';
import 'package:gn_data/src/nearby/socket_line.dart';
import 'package:gn_data/src/nearby/table_card.dart';
import 'package:gn_data/src/nearby/wifi_stand.dart';
import 'package:gn_domain/gn_domain.dart';

/// Phones on the same Wi-Fi, or on the hotspot of one of them. Works between
/// iPhone and Android.
final class WifiTransport implements NearbyTransport {
  WifiTransport(this._network);

  /// How often a table is asked who is there.
  static const _askEvery = Duration(seconds: 3);
  static const _patience = Duration(seconds: 2);

  /// A table that says nothing this many times in a row is gone.
  static const _misses = 2;

  final LocalNetwork _network;

  /// Where each table was last seen.
  final _seen = <String, NetworkSpot>{};

  /// iPhones ask by themselves, the first time it is used.
  @override
  Future<NearbyAccess> access() async => NearbyAccess.ready;
  @override
  Future<NearbyAccess> askAccess() => access();

  @override
  Future<Result<NearbyStand>> host(NearbyTable table) async {
    try {
      return Ok(await WifiStand.open(table, _network));
    } on SocketException catch (error) {
      return Err(NetworkFailure('$error'));
    }
  }

  @override
  Stream<Result<List<NearbyTable>>> find() {
    // Closed by whoever listens.
    // ignore: close_sinks
    late final StreamController<Result<List<NearbyTable>>> found;
    late final _Search search;
    found = StreamController(
      onListen: () => search = _Search(this, found.add)..start(),
      onCancel: () => search.stop(),
    );
    return found.stream;
  }

  @override
  Future<Result<NearbyLine>> join(NearbyTable table) async {
    if (_seen[table.id] case final spot?) {
      if (await _connect(spot, table.id) case (_, final line)?) return Ok(line);
    }
    // Its phone may have a new address, or the app was closed meanwhile.
    if (await _look(table.id) case final spot?) {
      if (await _connect(spot, table.id) case (_, final line)?) return Ok(line);
    }
    return const Err(NetworkFailure());
  }

  /// Where the table with [id] is now, or null when it isn't around.
  Future<NetworkSpot?> _look(String id) async {
    final isHere = Completer<bool>();
    final looking = find().listen((result) {
      final tables = result.valueOrNull ?? const [];
      if (!isHere.isCompleted && tables.any((one) => one.id == id)) {
        isHere.complete(true);
      }
    });
    final found = await isHere.future.timeout(
      _askEvery + _patience,
      onTimeout: () => false,
    );
    unawaited(looking.cancel());
    return found ? _seen[id] : null;
  }

  /// The table at [spot] and a line to it. Null when nobody answers, or when
  /// it is another one than [id].
  Future<(NearbyTable, SocketLine)?> _connect(
    NetworkSpot spot, [
    String? id,
  ]) async {
    // Closed with the line over it.
    // ignore: close_sinks
    final socket = await _network.overWifi(() => _reach(spot));
    if (socket == null) return null;
    final line = SocketLine(socket, keepsFirst: false);
    final table = TableCard.read(
      await line.first.timeout(_patience, onTimeout: () => null),
    );
    if (table == null || (id != null && table.id != id)) {
      unawaited(line.close());
      return null;
    }
    return (table, line);
  }

  /// A phone can have several addresses, and not all of them can be reached
  /// from here. The first to answer is as good as any.
  static Future<Socket?> _reach(NetworkSpot spot) {
    final answer = Completer<Socket?>();
    var waiting = spot.addresses.length;
    if (waiting == 0) return Future.value();
    for (final address in spot.addresses) {
      unawaited(
        Socket.connect(address, spot.port, timeout: _patience).then(
          (socket) =>
              answer.isCompleted ? socket.destroy() : answer.complete(socket),
          onError: (Object _) {
            if (--waiting == 0 && !answer.isCompleted) answer.complete(null);
          },
        ),
      );
    }
    return answer.future;
  }
}

/// Looks for tables until it is stopped.
final class _Search {
  _Search(this._transport, this._tell);

  final WifiTransport _transport;
  final void Function(Result<List<NearbyTable>> result) _tell;
  final _tables = <String, (NearbyTable, int misses)>{};
  List<NetworkSpot> _spots = const [];
  StreamSubscription<List<NetworkSpot>>? _names;
  Timer? _again;
  bool _isBlind = false;
  bool _isAsking = false;
  bool _isStopped = false;

  void start() {
    _names = _transport._network.find().listen((spots) {
      _isBlind = false;
      _spots = spots;
      unawaited(_ask());
    }, onError: (Object _) => _isBlind = true);
    _again = Timer.periodic(WifiTransport._askEvery, (_) => _ask());
    unawaited(_ask());
  }

  Future<void> stop() async {
    _isStopped = true;
    _again?.cancel();
    await _names?.cancel();
  }

  Future<void> _ask() async {
    if (_isAsking || _isStopped) return;
    _isAsking = true;
    final asked = _spots;
    final router = await _router();
    final spots = [
      ...asked,
      if (router != null) (addresses: [router], port: WifiStand.usualPort),
    ];
    final here = <String, NearbyTable>{};
    await Future.wait([for (final spot in spots) _knock(spot, here)]);
    _isAsking = false;
    if (_isStopped) return;
    for (final id in [..._tables.keys]) {
      if (here.containsKey(id)) continue;
      final (table, misses) = _tables[id]!;
      if (misses + 1 >= WifiTransport._misses) {
        _tables.remove(id);
      } else {
        _tables[id] = (table, misses + 1);
      }
    }
    for (final MapEntry(:key, :value) in here.entries) {
      _tables[key] = (value, 0);
    }
    _tell(
      _isBlind && _tables.isEmpty
          ? const Err(NetworkFailure())
          : Ok([for (final (table, _) in _tables.values) table]),
    );
    if (!identical(asked, _spots)) unawaited(_ask());
  }

  Future<void> _knock(NetworkSpot spot, Map<String, NearbyTable> here) async {
    if (await _transport._connect(spot) case (final table, final line)?) {
      here[table.id] = table;
      _transport._seen[table.id] = spot;
      unawaited(line.close());
    }
  }

  Future<String?> _router() async {
    try {
      return await _transport._network.router();
    } on Object {
      return null;
    }
  }
}
