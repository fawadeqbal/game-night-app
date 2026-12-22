import 'dart:async';

import 'package:drift/drift.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/local/local_database.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/sync/answer_rules.dart';
import 'package:gn_data/src/sync/local_copies.dart';
import 'package:gn_domain/gn_domain.dart' as domain;

/// Sends the actions that `Backend.act` put in the outbox, oldest first. The
/// server applies each id once, so sending one again is always safe.
final class LocalOutbox implements domain.Outbox {
  LocalOutbox(this._backend);

  /// Times an action may fail for a reason nobody expected before it goes, so
  /// one bad action can't hold up the rest for ever.
  static const _tries = 3;

  final Backend _backend;
  final _refused = StreamController<domain.RefusedAction>.broadcast();
  Future<Result<void>>? _sending;

  LocalCopies get _copies => _backend.copies!;
  LocalDatabase get _database => _copies.database;

  @override
  Stream<domain.RefusedAction> get refused => _refused.stream;

  @override
  Stream<int> watchWaiting() {
    final count = _database.outbox.id.count();
    return (_database.selectOnly(_database.outbox)..addColumns([count]))
        .map((row) => row.read(count)!)
        .watchSingle()
        .distinct();
  }

  /// Sends everything that waits. Fails when the connection does, with the
  /// rest still waiting.
  Future<Result<void>> flush() =>
      _sending ??= _flush().whenComplete(() => _sending = null);

  Future<Result<void>> _flush() async {
    for (var next = await _oldest(); next != null; next = await _oldest()) {
      final entry = next;
      final result = await _backend.run('act_once', {
        'p_request_id': entry.requestId,
        'p_action': entry.action,
        'p_params': entry.params,
      });
      switch (result) {
        case Ok():
          await _remove(entry);
          _copies.changed(touches(entry.action));
        // Signed out by the server. Signing in again as the same player sends
        // the rest.
        case Err(failure: NetworkFailure() || AuthFailure()):
          return result;
        case Err(failure: UnexpectedFailure()) when entry.attempts + 1 < _tries:
          await _countTry(entry);
          return const Err(NetworkFailure('outbox'));
        case Err(:final failure):
          await _remove(entry);
          _refused.add(domain.RefusedAction(entry.action, failure));
          _copies.changed(touches(entry.action));
      }
    }
    return const Ok(null);
  }

  Future<OutboxEntry?> _oldest() =>
      (_database.select(_database.outbox)
            ..orderBy([(o) => OrderingTerm.asc(o.id)])
            ..limit(1))
          .getSingleOrNull();

  Future<void> _remove(OutboxEntry entry) =>
      (_database.delete(_database.outbox)..whereSamePrimaryKey(entry)).go();

  Future<void> _countTry(OutboxEntry entry) =>
      (_database.update(_database.outbox)..whereSamePrimaryKey(entry)).write(
        OutboxCompanion(attempts: Value(entry.attempts + 1)),
      );

  Future<void> dispose() => _refused.close();
}
