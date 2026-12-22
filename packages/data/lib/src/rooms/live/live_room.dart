import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_data/src/rooms/live/room_signals.dart';
import 'package:gn_data/src/rooms/live/room_wire.dart';
import 'package:gn_data/src/rooms/room_mappers.dart';
import 'package:gn_domain/gn_domain.dart';

/// A [RoomChannel] over a [RoomWire].
///
/// The wire is quick but can drop news. The database can't, so every change
/// reads the room again and compares its newest event ids with what has been
/// given to the listener; anything missing is fetched. A beat every five
/// seconds covers a wire that is down or has gone quiet.
final class LiveRoom implements RoomChannel {
  LiveRoom(
    this._rooms,
    this._wire, {
    required this.code,
    required this.userId,
    required this.name,
    required this.watching,
  });

  static const beat = Duration(seconds: 5);

  /// Beats between readings of a room whose wire is up.
  static const _quietBeats = 4;

  /// Beats a wire may stay down before a fresh connection is made.
  static const _downBeats = 3;

  /// Beats between "I'm looking at this room" notes to the server.
  static const _hereBeats = 3;

  final RoomsRepository _rooms;
  final RoomWire _wire;
  final String code;
  final String userId;
  final String name;
  final bool watching;

  late final _updates = StreamController<RoomUpdate>(
    onListen: _open,
    onCancel: close,
  );
  StreamSubscription<WireNews>? _connection;
  Timer? _beat;
  Future<void>? _reading;
  bool _readAgain = false;

  RoomSnapshot? _snapshot;
  Map<String, Json> _people = const {};

  /// Every event up to this one has been given or was there before opening.
  int _caughtUp = 0;

  /// Events after [_caughtUp] that came over the wire.
  final _given = <int>{};
  int _lastMessage = 0;
  bool _chatRead = false;
  bool _up = false;
  bool _visible = true;
  bool _unreachable = false;
  bool _closed = false;
  bool _here = false;
  int _sinceRead = 0;
  int _sinceDown = 0;
  int _sinceHere = 0;

  @override
  Stream<RoomUpdate> get updates => _updates.stream;

  void _open() {
    _beat = Timer.periodic(beat, (_) => _onBeat());
    unawaited(refresh());
  }

  @override
  void send(RoomSignal signal) {
    if (!_up || _closed) return;
    final (event, payload) = signalToWire(signal);
    _wire.broadcast(event, payload);
  }

  @override
  void setVisible({required bool visible}) {
    if (_closed || visible == _visible) return;
    _visible = visible;
    _tellHere();
    if (visible) unawaited(refresh());
  }

  /// One reading at a time. A call during a reading asks for one more after
  /// it, because that reading may be from before the change.
  @override
  Future<void> refresh() {
    if (_closed) return Future.value();
    if (_reading case final reading?) {
      _readAgain = true;
      return reading;
    }
    return _reading = _readUntilCurrent().whenComplete(() => _reading = null);
  }

  Future<void> _readUntilCurrent() async {
    do {
      _readAgain = false;
      await _read();
    } while (_readAgain && !_closed);
  }

  Future<void> _read() async {
    _sinceRead = 0;
    final result = await _rooms.load(code);
    if (_closed) return;
    switch (result) {
      case Err(:final failure):
        _fail(failure);
      case Ok(value: null):
        _emit(const RoomUpdate.gone());
        await close();
      case Ok(:final value?):
        final first = _snapshot == null;
        if (first) _caughtUp = value.newestEvents.firstOrNull ?? 0;
        // State without its events would show a result before its roll, so
        // the room waits until the events are here too.
        if (!first && !await _catchUp(value)) return;
        if (_closed) return;
        _unreachable = false;
        _snapshot = value;
        _emit(RoomUpdate.changed(value));
        if (first) {
          _tellHere();
          unawaited(_connect());
        }
        if (!_chatRead) await _readChat();
    }
  }

  /// Gives the events in [snapshot] the wire didn't bring. False when they
  /// couldn't be read.
  Future<bool> _catchUp(RoomSnapshot snapshot) async {
    final newest = snapshot.newestEvents.firstOrNull ?? 0;
    if (newest <= _caughtUp) return true;
    final reachesBack = snapshot.newestEvents.any((id) => id <= _caughtUp);
    final missed = snapshot.newestEvents.any(
      (id) => id > _caughtUp && !_given.contains(id),
    );
    if (missed || !reachesBack) {
      final events = await _rooms.events(snapshot.room.id, after: _caughtUp);
      if (_closed) return false;
      switch (events) {
        case Err(:final failure):
          _fail(failure);
          return false;
        case Ok(:final value):
          value.forEach(_give);
      }
    }
    _caughtUp = newest;
    _given.removeWhere((id) => id <= newest);
    return true;
  }

  void _give(RoomEvent event) {
    if (event.id <= _caughtUp || !_given.add(event.id)) return;
    _emit(RoomUpdate.happened(event));
  }

  /// Chat is worth having but never worth an error: the next connection or
  /// message tries again.
  Future<void> _readChat() async {
    final room = _snapshot?.room.id;
    if (room == null) return;
    final result = await _rooms.messages(room, after: _lastMessage);
    if (_closed) return;
    if (result case Ok(:final value)) {
      final old = !_chatRead;
      _chatRead = true;
      for (final message in value) {
        _say(message, old: old);
      }
    }
  }

  void _say(RoomMessage message, {required bool old}) {
    if (message.id <= _lastMessage) return;
    _lastMessage = message.id;
    _emit(RoomUpdate.said(message, old: old));
  }

  Future<void> _connect() async {
    final room = _snapshot?.room;
    if (room == null) return;
    _sinceDown = 0;
    // The old one first: leaving a room's channel would close a newer
    // connection to the same room.
    final old = _connection;
    _connection = null;
    await old?.cancel();
    if (_closed || _connection != null) return;
    _connection = _wire.connect(room.id).listen(_onNews);
  }

  void _onNews(WireNews news) {
    if (_closed) return;
    switch (news) {
      case WireUp():
        _up = true;
        if (watching || _snapshot?.room.matchId != null) {
          _wire.track({'w': watching, 'n': name});
        }
        // Whatever happened while it was down.
        unawaited(refresh());
        if (_chatRead) unawaited(_readChat());
      case WireDown():
        _up = false;
      case WireRoomChanged():
        unawaited(refresh());
      case WireEvent(:final row):
        _give(eventFromRow(row));
      case WireMessage(:final row):
        // Before the chat has been read, reading it will bring this one too.
        if (_chatRead) _say(messageFromRow(row), old: false);
      case WireBroadcast(event: 'closed'):
        // Any phone could say so. The database knows.
        unawaited(refresh());
      case WireBroadcast(:final event, :final payload):
        final signal = signalFromWire(event, payload);
        if (signal != null) _emit(RoomUpdate.signalled(signal));
      case WirePresence(:final people):
        _people = people;
        _emit(RoomUpdate.watchers(_watchers()));
    }
  }

  List<RoomWatcher> _watchers() => [
    for (final MapEntry(:key, :value) in _people.entries)
      if (_snapshot?.player(key) == null)
        RoomWatcher(
          userId: key,
          name: switch (shortName(value['n'])) {
            '' => 'A fan',
            final name => name,
          },
        ),
  ];

  void _onBeat() {
    if (!_visible) return;
    if (!_up && _snapshot != null && ++_sinceDown >= _downBeats) {
      unawaited(_connect());
    }
    if (++_sinceRead >= (_up ? _quietBeats : 1)) {
      unawaited(refresh());
      unawaited(_readChat());
    }
    if (++_sinceHere >= _hereBeats) _tellHere();
  }

  /// Tells the server whether this player is looking at the room.
  void _tellHere() {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    final here =
        _visible && !_closed && !watching && snapshot.player(userId) != null;
    if (!here && !_here) return;
    _here = here;
    _sinceHere = 0;
    unawaited(_rooms.here(snapshot.room.id, looking: here));
  }

  /// Says so once, not on every beat.
  void _fail(Failure failure) {
    if (_unreachable) return;
    _unreachable = true;
    _emit(RoomUpdate.unreachable(failure));
  }

  void _emit(RoomUpdate update) {
    if (!_updates.isClosed) _updates.add(update);
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _up = false;
    _beat?.cancel();
    _tellHere();
    await _connection?.cancel();
    // Not awaited: it only completes once the listener has had everything.
    unawaited(_updates.close());
  }
}
