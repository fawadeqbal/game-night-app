import 'dart:async';
import 'dart:math';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/src/live_line.dart';
import 'package:gn_nearby/src/nearby_protocol.dart';
import 'package:gn_nearby/src/nearby_seat.dart';

/// A place at the table on somebody else's phone. When the line breaks it
/// comes back by itself, shows its token and gets everything it missed.
final class NearbyGuest implements NearbySeat {
  NearbyGuest({
    required this.userId,
    required this.name,
    required this.code,
    required this._connect,
    required this._clock,
    this.token,
    this.onToken,
  });

  /// Between tries to come back, slower each time.
  static const _tries = [1, 2, 3, 5];
  static const _patience = Duration(seconds: 12);

  @override
  final String userId;
  final String name;
  final String code;

  /// From an earlier visit. It gets this player's own place back.
  String? token;

  /// Something to keep, so the place is theirs after the app was closed.
  final void Function(String token)? onToken;
  final Future<Result<NearbyLine>> Function() _connect;
  final Clock _clock;

  final _updates = StreamController<RoomUpdate>.broadcast(sync: true);
  final _messages = <RoomMessage>[];
  final _questions = <String, _Question>{};

  /// So that questions from before the app was closed are never taken for
  /// these.
  final String _visit = Random.secure().nextInt(1 << 32).toRadixString(36);
  LiveLine? _line;
  Completer<Result<NearbyRefusal?>>? _door;
  Timer? _next;
  RoomSnapshot? _snapshot;
  int _asked = 0;
  int _lastSaid = 0;
  int _lastEvent = 0;
  int _failed = 0;
  bool _isClosed = false;

  @override
  RoomSnapshot? get snapshot => _isClosed ? null : _snapshot;
  @override
  List<RoomMessage> get messages => List.unmodifiable(_messages);
  @override
  Stream<RoomUpdate> get updates => _updates.stream;
  @override
  bool get canTalk => _line?.isOnNetwork ?? false;

  /// Knocks at the table. Answers with why it says no, or null when this
  /// player is in.
  Future<Result<NearbyRefusal?>> join() async {
    final result = await _connect();
    if (_isClosed) return const Ok(null);
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        final door = _door = Completer<Result<NearbyRefusal?>>();
        _open(value);
        final answer = await door.future.timeout(
          _patience,
          onTimeout: () => const Err(NetworkFailure()),
        );
        if (answer case Ok(value: null)) return answer;
        unawaited(close());
        return answer;
    }
  }

  void _open(NearbyLine line) {
    late final LiveLine live;
    live = LiveLine(
      line,
      onNote: _hear,
      onBroken: () {
        if (_line == live) _onBroken();
      },
    );
    _line = live;
    live.send(
      NearbyProtocol.note(NearbyProtocol.hello, {
        'v': NearbyProtocol.version,
        'id': userId,
        'name': name,
        'code': code,
        'token': ?token,
        'after': _lastSaid,
      }),
    );
  }

  void _onBroken() {
    _line = null;
    final door = _door;
    _door = null;
    if (door != null && _snapshot == null) {
      door.complete(const Err(NetworkFailure()));
      return;
    }
    if (_isClosed) return;
    if (_failed == 0) _tell(const RoomUpdate.unreachable(NetworkFailure()));
    _comeBack();
  }

  void _comeBack() {
    _next?.cancel();
    final wait = _tries[min(_failed++, _tries.length - 1)];
    _next = Timer(Duration(seconds: wait), () async {
      final result = await _connect();
      if (_isClosed) return;
      switch (result) {
        case Ok(:final value):
          _open(value);
        case Err():
          _comeBack();
      }
    });
  }

  void _hear(NearbyNote note) {
    switch (note['t']) {
      case NearbyProtocol.welcome:
        _onWelcome(note['token']! as String);
      case NearbyProtocol.refused:
        _onRefused(
          NearbyRefusal.values.asNameMap()[note['why']] ??
              NearbyRefusal.version,
        );
      case NearbyProtocol.room:
        _onRoom(note);
      case NearbyProtocol.event:
        _onEvent(RoomJson.event(note['event']));
      case NearbyProtocol.said:
        final message = RoomJson.message(note['message']);
        if (message.id <= _lastSaid) return;
        _lastSaid = message.id;
        _messages.add(message);
        _tell(RoomUpdate.said(message, old: note['old'] == true));
      case NearbyProtocol.signal:
        if (RoomJson.signal(note['signal']) case final signal?) {
          _tell(RoomUpdate.signalled(signal));
        }
      case NearbyProtocol.answer:
        _onAnswer(note);
      case NearbyProtocol.gone:
        _onGone();
    }
  }

  void _onWelcome(String token) {
    if (this.token != token) onToken?.call(token);
    this.token = token;
    _failed = 0;
    for (final question in _questions.values) {
      _line?.send(question.note);
    }
  }

  void _onRefused(NearbyRefusal why) {
    final door = _door;
    _door = null;
    if (door != null && _snapshot == null) {
      unawaited(_line?.close());
      _line = null;
      door.complete(Ok(why));
    } else {
      // Taken out while the line was broken.
      _onGone();
    }
  }

  void _onRoom(NearbyNote note) {
    final there = DateTime.parse(note['now']! as String);
    final ahead = _clock.now().difference(there);
    final read = RoomJson.snapshot(note['room']);
    final snapshot = _snapshot = read.copyWith(
      room: read.room.copyWith(
        turnDeadline: read.room.turnDeadline?.add(ahead),
      ),
    );
    // A move that was made while the line was broken.
    if (snapshot.lastMove case final move? when move.id > _lastEvent) {
      if (_lastEvent > 0) _onEvent(move);
    }
    _lastEvent = snapshot.newestEvents.fold(_lastEvent, max);
    _tell(RoomUpdate.changed(snapshot));
    _door?.complete(const Ok(null));
    _door = null;
  }

  void _onEvent(RoomEvent event) {
    if (event.id <= _lastEvent) return;
    _lastEvent = event.id;
    _tell(RoomUpdate.happened(event));
  }

  void _onAnswer(NearbyNote note) {
    final question = _questions.remove('${note['n']}');
    if (question == null) return;
    question.patience.cancel();
    question.answer.complete(
      note['no'] is String
          ? Err(RuleFailure.fromMessage(note['no']! as String))
          : Ok(note['ok']),
    );
    final what = question.note['do'];
    final hasLeft =
        what == NearbyAsk.leave.name || what == NearbyAsk.forfeit.name;
    if (hasLeft && note['no'] == null) unawaited(close());
  }

  void _onGone() {
    _tell(const RoomUpdate.gone());
    unawaited(close());
  }

  void _tell(RoomUpdate update) {
    if (!_updates.isClosed) _updates.add(update);
  }

  /// Waits for the line to come back for as long as anyone would. The host
  /// answers each question once, however often it hears it.
  @override
  Future<Result<Object?>> ask(NearbyAsk what, [NearbyNote more = const {}]) {
    if (_isClosed) return Future.value(const Err(NetworkFailure()));
    final id = '$_visit-${++_asked}';
    final question = _Question(
      NearbyProtocol.note(NearbyProtocol.ask, {
        'n': id,
        'do': what.name,
        'with': more,
      }),
      Timer(_patience, () {
        _questions.remove(id)?.answer.complete(const Err(NetworkFailure()));
      }),
    );
    _questions[id] = question;
    _line?.send(question.note);
    return question.answer.future;
  }

  @override
  void send(RoomSignal signal) => _line?.send(
    NearbyProtocol.note(NearbyProtocol.signal, {
      'signal': RoomJson.ofSignal(signal),
    }),
  );

  @override
  Future<void> close() async {
    if (_isClosed) return;
    _isClosed = true;
    _next?.cancel();
    for (final question in _questions.values) {
      question.patience.cancel();
      question.answer.complete(const Err(NetworkFailure()));
    }
    _questions.clear();
    await _line?.close();
    await _updates.close();
  }
}

final class _Question {
  _Question(this.note, this.patience);

  final NearbyNote note;
  final Timer patience;
  final answer = Completer<Result<Object?>>();
}
