/// Phones that aren't there, for tests: they reach each other through memory,
/// and a test can break their lines.
library;

import 'dart:async';
import 'dart:convert';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// The air between the phones of a test.
final class PretendAir implements NearbyTransport {
  final _tables = <String, (NearbyTable, _PretendStand)>{};
  final _changes = StreamController<void>.broadcast(sync: true);
  final _lines = <_PretendLine>[];

  NearbyAccess allowed = NearbyAccess.ready;

  /// What the player says when asked.
  NearbyAccess answer = NearbyAccess.ready;

  /// Nobody reaches anybody.
  bool isDead = false;

  /// One Wi-Fi, and not only Bluetooth.
  bool isOnNetwork = true;

  /// Breaks every line there is.
  void breakLines() {
    for (final line in [..._lines]) {
      line._break();
    }
  }

  List<NearbyTable> get tables => [
    if (!isDead)
      for (final (table, _) in _tables.values) table,
  ];

  @override
  Future<NearbyAccess> access() async => allowed;
  @override
  Future<NearbyAccess> askAccess() async => allowed = answer;

  @override
  Future<Result<NearbyStand>> host(NearbyTable table) async {
    final stand = _PretendStand(this, table.id);
    _tables[table.id] = (table, stand);
    _changes.add(null);
    return Ok(stand);
  }

  @override
  Stream<Result<List<NearbyTable>>> find() => Stream.multi((listener) {
    listener.add(Ok(tables));
    final changes = _changes.stream.listen((_) => listener.add(Ok(tables)));
    listener.onCancel = changes.cancel;
  });

  @override
  Future<Result<NearbyLine>> join(NearbyTable table) async {
    final stand = isDead ? null : _tables[table.id]?.$2;
    if (stand == null) return const Err(NetworkFailure());
    final here = _PretendLine(this);
    final there = _PretendLine(this);
    here._other = there;
    there._other = here;
    _lines.addAll([here, there]);
    stand._lines.add(there);
    return Ok(here);
  }
}

final class _PretendStand implements NearbyStand {
  _PretendStand(this._air, this._id);

  final PretendAir _air;
  final String _id;
  final _lines = StreamController<NearbyLine>();

  @override
  Stream<NearbyLine> get lines => _lines.stream;

  @override
  Future<void> show(NearbyTable table) async {
    if (_air._tables[_id]?.$2 != this) return;
    _air._tables[_id] = (table, this);
    _air._changes.add(null);
  }

  @override
  Future<void> close() async {
    if (_air._tables[_id]?.$2 == this) _air._tables.remove(_id);
    _air._changes.add(null);
    unawaited(_lines.close());
  }
}

final class _PretendLine implements NearbyLine {
  _PretendLine(this._air);

  final PretendAir _air;
  final _notes = StreamController<NearbyNote>();
  late final _PretendLine _other;

  @override
  bool get isOnNetwork => _air.isOnNetwork;

  @override
  Stream<NearbyNote> get notes => _notes.stream;

  /// Through text and back, as on a real line.
  @override
  void send(NearbyNote note) {
    final text = jsonEncode(note);
    if (!_other._notes.isClosed) {
      _other._notes.add((jsonDecode(text) as Map).cast());
    }
  }

  void _break() {
    if (!_notes.isClosed) unawaited(_notes.close());
  }

  @override
  Future<void> close() async {
    _break();
    _other._break();
  }
}
