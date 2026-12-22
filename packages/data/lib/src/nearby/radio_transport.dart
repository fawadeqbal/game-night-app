import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/nearby/nearby_radio.dart';
import 'package:gn_data/src/nearby/table_card.dart';
import 'package:gn_domain/gn_domain.dart';

/// Tables over a [NearbyRadio]: two Android phones with no Wi-Fi, no mobile
/// data and nothing to set up.
final class RadioTransport implements NearbyTransport {
  RadioTransport(this._radio);

  static const _toConnect = Duration(seconds: 12);
  static const _toFind = Duration(seconds: 8);

  final NearbyRadio _radio;
  final _lines = <String, _RadioLine>{};
  final _phoneOf = <String, String>{};

  /// As long as the app is open.
  // ignore: cancel_subscriptions
  StreamSubscription<RadioEvent>? _events;
  _RadioStand? _stand;
  final _found = <String, NearbyTable>{};
  final _searches = <StreamController<Result<List<NearbyTable>>>>{};
  final _connecting = <String, Completer<NearbyLine?>>{};

  @override
  Future<NearbyAccess> access() => _radio.access();
  @override
  Future<NearbyAccess> askAccess() => _radio.askAccess();

  Future<bool> _isReady() async {
    if (await access() != NearbyAccess.ready) return false;
    _events ??= _radio.events.listen(_onEvent);
    return true;
  }

  @override
  Future<Result<NearbyStand>> host(NearbyTable table) async {
    if (!await _isReady()) return const Err(NetworkFailure('not allowed'));
    try {
      await _radio.show(TableCard.writeShort(table));
      return Ok(_stand = _RadioStand(this, table));
    } on Object catch (error) {
      return Err(NetworkFailure('$error'));
    }
  }

  @override
  Stream<Result<List<NearbyTable>>> find() {
    late final StreamController<Result<List<NearbyTable>>> search;
    search = StreamController(
      onListen: () async {
        _searches.add(search);
        if (_searches.length > 1) return search.add(_tables);
        try {
          if (!await _isReady()) throw const NetworkFailure('not allowed');
          if (_searches.isNotEmpty) await _radio.look();
          if (!search.isClosed) search.add(_tables);
        } on Object catch (error) {
          if (!search.isClosed) search.add(Err(NetworkFailure('$error')));
        }
      },
      onCancel: () async {
        _searches.remove(search);
        unawaited(search.close());
        if (_searches.isNotEmpty) return;
        _found.clear();
        await _quietly(_radio.stopLooking);
      },
    );
    return search.stream;
  }

  Result<List<NearbyTable>> get _tables => Ok([..._found.values]);

  @override
  Future<Result<NearbyLine>> join(NearbyTable table) async {
    if (!await _isReady()) return const Err(NetworkFailure('not allowed'));
    final last = _phoneOf[table.id];
    if (last != null) {
      if (await _connect(last) case final line?) return Ok(line);
    }
    // The other app was closed meanwhile, which gives its phone a new name.
    final now = await _look(table.id, except: last);
    if (now != null) {
      if (await _connect(now) case final line?) return Ok(line);
    }
    return const Err(NetworkFailure());
  }

  Future<String?> _look(String id, {String? except}) async {
    final isHere = Completer<String?>();
    final looking = find().listen((_) {
      final phone = _phoneOf[id];
      if (phone != null && phone != except && !isHere.isCompleted) {
        isHere.complete(phone);
      }
    });
    final phone = await isHere.future.timeout(_toFind, onTimeout: () => null);
    unawaited(looking.cancel());
    return phone;
  }

  Future<NearbyLine?> _connect(String phone) async {
    final answer = _connecting[phone] ??= Completer();
    try {
      await _radio.connect(phone);
      return await answer.future.timeout(_toConnect, onTimeout: () => null);
    } on Object {
      return null;
    } finally {
      final _ = _connecting.remove(phone);
    }
  }

  void _onEvent(RadioEvent event) {
    final phone = event.phone;
    switch (event) {
      case RadioFound(:final name):
        final table = TableCard.readShort(name);
        if (table == null) return;
        _phoneOf[table.id] = phone;
        _found[phone] = table;
        _tellFound();
      case RadioLost():
        if (_found.remove(phone) != null) _tellFound();
      case RadioConnected(:final cameToUs):
        final line = _lines[phone] = _RadioLine(
          _radio,
          phone,
          onClosed: _lines.remove,
        );
        if (cameToUs) {
          _stand?._come(line);
        } else {
          final answer = _connecting[phone];
          if (answer != null && !answer.isCompleted) {
            answer.complete(line);
          } else {
            // Too late: nobody waits for it any more.
            unawaited(line.close());
          }
        }
      case RadioHeard(:final bytes):
        _lines[phone]?._hear(bytes);
      case RadioClosed():
        final answer = _connecting[phone];
        if (answer != null && !answer.isCompleted) answer.complete(null);
        _lines.remove(phone)?._end();
    }
  }

  void _tellFound() {
    for (final search in _searches) {
      search.add(_tables);
    }
  }
}

final class _RadioStand implements NearbyStand {
  _RadioStand(this._transport, this._table);

  final RadioTransport _transport;
  final _lines = StreamController<NearbyLine>();
  NearbyTable _table;

  bool get _isOpen => _transport._stand == this;

  @override
  Stream<NearbyLine> get lines => _lines.stream;

  void _come(NearbyLine line) => _lines.add(line);

  @override
  Future<void> show(NearbyTable table) async {
    final text = TableCard.writeShort(table);
    if (!_isOpen || text == TableCard.writeShort(_table)) return;
    _table = table;
    await _quietly(() => _transport._radio.show(text));
  }

  @override
  Future<void> close() async {
    if (!_isOpen) return;
    _transport._stand = null;
    unawaited(_lines.close());
    await _quietly(_transport._radio.stopShowing);
  }
}

/// Notes in pieces small enough for the radio. The first byte of each says
/// whether more follow.
final class _RadioLine implements NearbyLine {
  _RadioLine(this._radio, this._phone, {required this._onClosed});

  static const _last = 0;
  static const _more = 1;
  static const _piece = NearbyRadio.mostBytes - 1;
  static const _longest = 512 * 1024;

  final NearbyRadio _radio;
  final String _phone;
  final void Function(String phone) _onClosed;
  final _notes = StreamController<NearbyNote>();
  final _heard = BytesBuilder(copy: false);

  @override
  bool get isOnNetwork => false;

  @override
  Stream<NearbyNote> get notes => _notes.stream;

  @override
  void send(NearbyNote note) {
    if (_notes.isClosed) return;
    final bytes = utf8.encode(jsonEncode(note));
    for (var from = 0; from < bytes.length; from += _piece) {
      final isLast = from + _piece >= bytes.length;
      final piece = BytesBuilder(copy: false)
        ..addByte(isLast ? _last : _more)
        ..add(
          Uint8List.sublistView(
            bytes,
            from,
            isLast ? bytes.length : from + _piece,
          ),
        );
      unawaited(_quietly(() => _radio.send(_phone, piece.takeBytes())));
    }
  }

  void _hear(Uint8List piece) {
    if (_notes.isClosed || piece.isEmpty) return;
    _heard.add(Uint8List.sublistView(piece, 1));
    if (_heard.length > _longest) return unawaited(close());
    if (piece.first == _more) return;
    try {
      _notes.add((jsonDecode(utf8.decode(_heard.takeBytes())) as Map).cast());
    } on Object {
      unawaited(close());
    }
  }

  void _end() {
    if (!_notes.isClosed) unawaited(_notes.close());
  }

  @override
  Future<void> close() async {
    if (_notes.isClosed) return;
    _end();
    _onClosed(_phone);
    await _quietly(() => _radio.disconnect(_phone));
  }
}

/// The radio may be off by now. Whoever waits for something hears of it in
/// other ways.
Future<void> _quietly(Future<void> Function() what) async {
  try {
    await what();
  } on Object {
    return;
  }
}
