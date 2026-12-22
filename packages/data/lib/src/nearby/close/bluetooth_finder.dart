import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/nearby/close/close_parcels.dart';
import 'package:gn_data/src/nearby/close/close_radio.dart';
import 'package:gn_data/src/nearby/close/close_sense.dart';
import 'package:gn_domain/gn_domain.dart';

/// Another phone in reach.
final class _Other {
  final sense = CloseSense();
  CloseCard? card;

  /// Whether it has our card.
  bool isGreeted = false;

  /// The last thing handed over. The next waits for it.
  Future<void> _line = Future.value();

  Future<bool> inTurn(Future<void> Function() hand) {
    final done = _line.then((_) async {
      try {
        await hand();
        return true;
      } on Object {
        return false;
      }
    });
    _line = done;
    return done;
  }
}

/// Phones held close, over a [CloseRadio].
///
/// A phone never shows its player's card. It hands the card to a phone that it
/// finds close itself, so nobody can read it from across the room.
final class BluetoothFinder implements ProximityFinder {
  BluetoothFinder(
    this._radio, {
    this._clock = const SystemClock(),
    Random? chance,
  }) : _chance = chance ?? Random.secure();

  static const _beat = Duration(milliseconds: 400);

  /// How long one code is shown, so that nobody can follow a phone by it.
  static const _codeLasts = Duration(minutes: 10);

  final CloseRadio _radio;
  final Clock _clock;
  final Random _chance;

  final _mail = CloseMailbox();
  final _notes = StreamController<(ClosePhone, NearbyNote)>.broadcast();
  final _others = <String, _Other>{};

  /// Only while someone listens to [around].
  StreamController<Result<List<ClosePhone>>>? _search;
  StreamSubscription<CloseEvent>? _events;
  Timer? _timer;
  late CloseCard _mine;
  late String _code;
  late DateTime _codeSince;
  int _number = 0;
  List<ClosePhone> _shown = const [];

  @override
  Future<NearbyAccess> access() => _radio.access();
  @override
  Future<NearbyAccess> askAccess() => _radio.askAccess();
  @override
  Stream<(ClosePhone, NearbyNote)> get notes => _notes.stream;

  @override
  Stream<Result<List<ClosePhone>>> around(CloseCard card) {
    late final StreamController<Result<List<ClosePhone>>> search;
    search = StreamController(
      onListen: () => _start(search, card),
      onCancel: () => _stop(search),
    );
    return search.stream;
  }

  Future<void> _start(
    StreamController<Result<List<ClosePhone>>> search,
    CloseCard card,
  ) async {
    if (_search case final last?) await _stop(last);
    _search = search;
    _mine = card;
    try {
      if (await access() != NearbyAccess.ready) {
        throw const NetworkFailure('not allowed');
      }
      if (_search != search) return;
      _events = _radio.events.listen(_onEvent);
      await _showNewCode();
      if (_search != search) return;
      _timer = Timer.periodic(_beat, (_) => _look());
      search.add(const Ok([]));
    } on Object catch (error) {
      if (_search == search) search.add(Err(NetworkFailure('$error')));
    }
  }

  Future<void> _stop(StreamController<Result<List<ClosePhone>>> search) async {
    if (_search != search) return;
    _search = null;
    _timer?.cancel();
    unawaited(_events?.cancel());
    _others.clear();
    _mail.clear();
    _shown = const [];
    unawaited(search.close());
    try {
      await _radio.stop();
    } on Object {
      // Bluetooth was switched off, which stops it as well.
    }
  }

  Future<void> _showNewCode() {
    _code = CloseCode.next(_chance);
    _codeSince = _clock.now();
    return _radio.start(_code);
  }

  void _onEvent(CloseEvent event) {
    switch (event) {
      case CloseSeen(:final code, :final strength):
        if (!CloseCode.isOne(code) || code == _code) return;
        (_others[code] ??= _Other()).sense.see(strength, _clock.now());
      case CloseHeard(:final bytes):
        if (_mail.take(bytes) case (final from, final note?)) {
          _hear(from, note);
        }
    }
  }

  void _hear(String from, NearbyNote note) {
    // A code nobody shows is made up.
    final other = _others[from];
    if (other == null) return;
    switch (note) {
      case {'t': 'hi', 'id': final String id, 'name': final String name}:
        other.card = CloseCard(userId: id, name: name);
        other.sense.isWanted = true;
        _look();
      case {'t': 'note', 'note': final NearbyNote said}:
        final phone = _shown.where((phone) => phone.code == from).firstOrNull;
        if (phone != null) _notes.add((phone, said));
    }
  }

  void _look() {
    final now = _clock.now();
    _others.removeWhere((code, other) {
      final isGone = other.sense.isGone(now);
      if (isGone) _mail.forget(code);
      return isGone;
    });
    final close = [
      for (final MapEntry(key: code, value: other) in _others.entries)
        if (other.sense.isClose(now)) (code, other),
    ]..sort((a, b) => b.$2.sense.strength.compareTo(a.$2.sense.strength));
    for (final (code, other) in close) {
      if (!other.isGreeted) unawaited(_greet(code, other));
    }
    final phones = [
      for (final (code, other) in close)
        if (other.card case final card?) ClosePhone(code, card),
    ];
    // Two phones that are about as close would change places all the time.
    if (phones.length != _shown.length || !phones.every(_shown.contains)) {
      _shown = phones;
      _search?.add(Ok(phones));
    }
    if (close.isEmpty && now.difference(_codeSince) > _codeLasts) {
      unawaited(_showNewCode().onError((_, _) {}));
    }
  }

  /// Tries again on the next look if it doesn't arrive.
  Future<void> _greet(String code, _Other other) async {
    other.isGreeted = true;
    other.isGreeted = await _hand(code, other, {
      't': 'hi',
      'id': _mine.userId,
      'name': _mine.name,
    });
  }

  @override
  Future<bool> tell(ClosePhone phone, NearbyNote note) async {
    final other = _others[phone.code];
    if (other == null) return false;
    return _hand(phone.code, other, {'t': 'note', 'note': note});
  }

  Future<bool> _hand(String code, _Other other, NearbyNote note) {
    final pieces = CloseParcels.cut(_code, _number++, note);
    return other.inTurn(() async {
      for (final Uint8List piece in pieces) {
        await _radio.say(code, piece);
      }
    });
  }
}
