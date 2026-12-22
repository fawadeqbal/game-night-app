import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_nearby/src/live_line.dart';
import 'package:gn_nearby/src/nearby_protocol.dart';
import 'package:gn_nearby/src/nearby_referee.dart';
import 'package:gn_nearby/src/nearby_seat.dart';

/// A table as the host's phone keeps it, to open it again another day.
typedef NearbySave = ({
  RoomSnapshot snapshot,
  List<RoomMessage> messages,

  /// What each guest shows to get their place back, by user id.
  Map<String, String> tokens,
});

/// The table on the phone that opened it: the referee and the lines to
/// everyone else.
final class NearbyHost implements NearbySeat {
  NearbyHost(
    NearbySave save, {
    required GameEngines engines,
    required Clock clock,
    Random? random,
    this.onSave,
  }) : _random = random ?? Random.secure(),
       _clock = clock,
       _tokens = {...save.tokens} {
    _referee = NearbyReferee(
      save.snapshot,
      engines: engines,
      clock: clock,
      random: _random,
      messages: save.messages,
      onUpdate: _onUpdate,
    );
    _referee.resume();
  }

  static const _triesPerPhone = 3;
  static const _triesInAll = 12;
  static const _pause = Duration(minutes: 1);
  static const _toSayHello = Duration(seconds: 10);
  static const _answersKept = 24;
  static const _mostStrangers = 12;

  /// With everything it takes to go on after a break, whenever that changes.
  /// Null once the table is closed.
  final void Function(NearbySave? save)? onSave;
  final Random _random;
  final Clock _clock;
  final Map<String, String> _tokens;
  final _removed = <String>{};
  final _lines = <String, LiveLine>{};
  final _strangers = <LiveLine>{};

  /// What was answered, by player and question. A phone that lost the line
  /// asks again, and must not play twice.
  final _answers = <String, LinkedHashMap<String, NearbyNote>>{};
  final _updates = StreamController<RoomUpdate>.broadcast(sync: true);
  late final NearbyReferee _referee;
  StreamSubscription<NearbyLine>? _coming;
  NearbyStand? _stand;
  DateTime? _closedUntil;
  int _wrongTries = 0;

  @override
  String get userId => _referee.snapshot.room.hostId;
  @override
  RoomSnapshot? get snapshot => _referee.isOpen ? _referee.snapshot : null;
  @override
  List<RoomMessage> get messages => _referee.messages;
  @override
  Stream<RoomUpdate> get updates => _updates.stream;
  @override
  bool get canTalk =>
      _lines.isEmpty || _lines.values.any((line) => line.isOnNetwork);

  /// The table as other phones find it.
  NearbyTable get table {
    final RoomSnapshot(:room, :players) = _referee.snapshot;
    return NearbyTable(
      id: room.id,
      version: NearbyProtocol.version,
      hostName: _referee.snapshot.player(room.hostId)?.name ?? '',
      game: room.game,
      players: players.length,
      places: room.maxPlayers,
      isPlaying: room.status == RoomStatus.playing,
    );
  }

  /// Lets others in through [stand]. The one before is closed.
  Future<void> open(NearbyStand stand) async {
    unawaited(_coming?.cancel());
    await _stand?.close();
    _stand = stand;
    _coming = stand.lines.listen(_greet);
  }

  @override
  Future<Result<Object?>> ask(
    NearbyAsk what, [
    NearbyNote more = const {},
  ]) async {
    try {
      final answer = _referee.ask(userId, what, more);
      // The host left, and with them the table.
      if (!_referee.isOpen) unawaited(_shut());
      return Ok(answer);
    } on RuleFailure catch (failure) {
      return Err(failure);
    }
  }

  @override
  void send(RoomSignal signal) =>
      _broadcast(NearbyProtocol.signal, {'signal': RoomJson.ofSignal(signal)});

  @override
  Future<void> close() async {
    _referee.close();
    await _shut();
  }

  /// Leaves the table as it is, to go on with it later.
  Future<void> pause() => _shut();

  Future<void> _shut() async {
    // What was just said still has to get there.
    await Future<void>.delayed(Duration.zero);
    unawaited(_coming?.cancel());
    await Future.wait([
      for (final line in [..._lines.values, ..._strangers]) line.close(),
    ]);
    _lines.clear();
    _strangers.clear();
    await _stand?.close();
    if (!_updates.isClosed) await _updates.close();
  }

  // Someone at the door.

  void _greet(NearbyLine line) {
    if (_strangers.length >= _mostStrangers) return unawaited(line.close());
    late final LiveLine live;
    late final Timer patience;
    String? guest;
    var tries = 0;
    live = LiveLine(
      line,
      onBroken: () {
        patience.cancel();
        _strangers.remove(live);
        // Unless they are back on another line already.
        if (guest != null && _lines[guest] == live) {
          _lines.remove(guest);
          _referee.dropped(guest!);
        }
      },
      onNote: (note) {
        if (guest case final guest?) return _hear(guest, live, note);
        if (note['t'] != NearbyProtocol.hello) return;
        try {
          guest = _admit(note, live);
          patience.cancel();
          _strangers.remove(live);
        } on NearbyRefusal catch (why) {
          live.send(
            NearbyProtocol.note(NearbyProtocol.refused, {'why': why.name}),
          );
          if (why != NearbyRefusal.wrongCode || ++tries >= _triesPerPhone) {
            _strangers.remove(live);
            unawaited(Future(live.close));
          }
        }
      },
    );
    _strangers.add(live);
    patience = Timer(_toSayHello, () {
      if (_strangers.remove(live)) unawaited(live.close());
    });
  }

  /// Lets a phone in and says who it is, or throws a [NearbyRefusal].
  String _admit(NearbyNote hello, LiveLine line) {
    if (hello['v'] != NearbyProtocol.version) throw NearbyRefusal.version;
    final id = hello['id']! as String;
    final token = _tokens[id];
    final isBack = token != null && hello['token'] == token;
    if (_removed.contains(id)) throw NearbyRefusal.removed;
    if (!isBack) {
      _checkCode(hello['code']);
      // With the code they get their own place back while nobody sits in it.
      if (_lines.containsKey(id) || id == userId) throw NearbyRefusal.taken;
      final name = (hello['name']! as String).trim();
      final known = _referee.snapshot.player(id);
      if (known == null || known.forfeited) {
        _referee.join(
          RoomPlayer(
            userId: id,
            name: name.length > 20 ? name.substring(0, 20) : name,
            seat: 0,
          ),
        );
      }
      _tokens[id] = [
        for (var at = 0; at < 4; at++)
          _random.nextInt(1 << 32).toRadixString(36),
      ].join('-');
    } else if (_referee.snapshot.player(id) == null) {
      throw NearbyRefusal.removed;
    }
    final before = _lines[id];
    _lines[id] = line;
    unawaited(before?.close());
    _welcome(id, line, after: (hello['after'] as num?)?.toInt() ?? 0);
    _referee.returned(id);
    _save();
    return id;
  }

  void _checkCode(Object? code) {
    final now = _clock.now();
    if (_closedUntil?.isAfter(now) ?? false) throw NearbyRefusal.tooManyTries;
    if ('$code'.toUpperCase() == _referee.snapshot.room.code) return;
    if (++_wrongTries >= _triesInAll) {
      _wrongTries = 0;
      _closedUntil = now.add(_pause);
    }
    throw NearbyRefusal.wrongCode;
  }

  void _welcome(String id, LiveLine line, {required int after}) {
    line
      ..send(
        NearbyProtocol.note(NearbyProtocol.welcome, {'token': _tokens[id]}),
      )
      ..send(_roomNote());
    for (final message in _referee.messages) {
      if (message.id > after) line.send(_saidNote(message, isOld: true));
    }
  }

  void _hear(String guest, LiveLine line, NearbyNote note) {
    switch (note['t']) {
      case NearbyProtocol.ask:
        line.send(_answer(guest, note));
      case NearbyProtocol.signal:
        // Nobody speaks for someone else.
        final json = {
          ...note['signal']! as Map,
          'user': guest,
          'name': ?_referee.snapshot.player(guest)?.name,
        };
        final signal = RoomJson.signal(json);
        if (signal == null || signal is ClosedSignal) return;
        _updates.add(RoomUpdate.signalled(signal));
        _broadcast(NearbyProtocol.signal, {'signal': json}, guest);
    }
  }

  NearbyNote _answer(String guest, NearbyNote question) {
    final id = '${question['n']}';
    final kept = _answers[guest] ??= LinkedHashMap();
    if (kept[id] case final answer?) return answer;
    NearbyNote answer;
    try {
      final what = NearbyAsk.values.byName(question['do']! as String);
      final more = (question['with'] as Map?)?.cast<String, Object?>();
      final value = _referee.ask(guest, what, more ?? const {});
      if (what == NearbyAsk.leave || what == NearbyAsk.forfeit) {
        _tokens.remove(guest);
        // After the answer.
        final line = _lines.remove(guest);
        unawaited(Future(() => line?.close()));
      }
      answer = {'ok': value};
    } on RuleFailure catch (failure) {
      answer = {'no': failure.message};
      // A question this phone doesn't understand is no reason to hang up.
    } on Object {
      answer = {'no': "That move isn't allowed"};
    }
    kept[id] = NearbyProtocol.note(NearbyProtocol.answer, {'n': id, ...answer});
    if (kept.length > _answersKept) kept.remove(kept.keys.first);
    return kept[id]!;
  }

  // What everyone gets to know.

  void _onUpdate(RoomUpdate update) {
    switch (update) {
      case RoomChanged():
        for (final line in _lines.values) {
          line.send(_roomNote());
        }
        unawaited(_stand?.show(table));
        _save();
      case RoomHappened(:final event):
        _broadcast(NearbyProtocol.event, {'event': RoomJson.ofEvent(event)});
        if (event.kind == 'kick') _showOut(event.userId!);
      case RoomSaid(:final message):
        for (final line in _lines.values) {
          line.send(_saidNote(message, isOld: false));
        }
      case RoomGone():
        _broadcast(NearbyProtocol.gone);
        onSave?.call(null);
      default:
    }
    if (!_updates.isClosed) _updates.add(update);
  }

  void _showOut(String userId) {
    _removed.add(userId);
    _tokens.remove(userId);
    final line = _lines.remove(userId);
    line?.send(NearbyProtocol.note(NearbyProtocol.gone));
    unawaited(Future(() => line?.close()));
  }

  NearbyNote _roomNote() => NearbyProtocol.note(NearbyProtocol.room, {
    // The clocks of two phones are never the same.
    'now': _clock.now().toUtc().toIso8601String(),
    'room': RoomJson.ofSnapshot(_referee.snapshot),
  });

  NearbyNote _saidNote(RoomMessage message, {required bool isOld}) =>
      NearbyProtocol.note(NearbyProtocol.said, {
        'message': RoomJson.ofMessage(message),
        'old': isOld,
      });

  void _broadcast(String kind, [NearbyNote more = const {}, String? except]) {
    for (final MapEntry(key: id, value: line) in _lines.entries) {
      if (id != except) line.send(NearbyProtocol.note(kind, more));
    }
  }

  void _save() => onSave?.call((
    snapshot: _referee.snapshot,
    messages: _referee.messages,
    tokens: {..._tokens},
  ));
}
