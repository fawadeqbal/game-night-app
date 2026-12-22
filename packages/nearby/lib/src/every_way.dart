import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// Several ways to reach other phones at once, so nobody has to choose one: a
/// table is open on all of them, and found through any.
final class EveryWay implements NearbyTransport {
  /// The better ones first.
  EveryWay(this._ways);

  final List<NearbyTransport> _ways;

  /// Where each table was seen, so nobody waits for a way that can't work.
  final _seenOn = <String, Set<NearbyTransport>>{};

  /// What is still to ask for comes first: without it some friends stay out
  /// of sight.
  @override
  Future<NearbyAccess> access() async =>
      _sum(await Future.wait([for (final way in _ways) way.access()]));

  @override
  Future<NearbyAccess> askAccess() async => _sum([
    // One question at a time.
    for (final way in _ways) await way.askAccess(),
  ]);

  static NearbyAccess _sum(List<NearbyAccess> all) => [
    NearbyAccess.mustAsk,
    NearbyAccess.refused,
    NearbyAccess.off,
    NearbyAccess.ready,
  ].firstWhere(all.contains, orElse: () => NearbyAccess.missing);

  @override
  Future<Result<NearbyStand>> host(NearbyTable table) async {
    final results = await Future.wait([
      for (final way in _ways) way.host(table),
    ]);
    final stands = [for (final one in results) ?one.valueOrNull];
    return stands.isEmpty
        ? Err(results.first.failureOrNull ?? const NetworkFailure())
        : Ok(_Stands(stands));
  }

  @override
  Stream<Result<List<NearbyTable>>> find() {
    final looking = <StreamSubscription<Object?>>[];
    final latest = <NearbyTransport, Result<List<NearbyTable>>>{};
    // Closed by whoever listens.
    // ignore: close_sinks
    late final StreamController<Result<List<NearbyTable>>> found;

    void tell() {
      final all = <String, NearbyTable>{
        for (final way in _ways.reversed)
          for (final table in latest[way]?.valueOrNull ?? const <NearbyTable>[])
            table.id: table,
      };
      final hasFailed =
          latest.length == _ways.length &&
          latest.values.every((result) => !result.isOk);
      found.add(hasFailed ? latest[_ways.first]! : Ok([...all.values]));
    }

    found = StreamController(
      onListen: () {
        for (final way in _ways) {
          looking.add(
            way.find().listen((result) {
              latest[way] = result;
              for (final table in result.valueOrNull ?? const <NearbyTable>[]) {
                (_seenOn[table.id] ??= {}).add(way);
              }
              tell();
            }),
          );
        }
      },
      onCancel: () => Future.wait([for (final one in looking) one.cancel()]),
    );
    return found.stream;
  }

  @override
  Future<Result<NearbyLine>> join(NearbyTable table) async {
    Result<NearbyLine> result = const Err(NetworkFailure());
    final seenOn = _seenOn[table.id] ?? const {};
    for (final way in [
      ..._ways.where(seenOn.contains),
      ..._ways.where((way) => !seenOn.contains(way)),
    ]) {
      result = await way.join(table);
      if (result.isOk) return result;
    }
    return result;
  }
}

final class _Stands implements NearbyStand {
  _Stands(this._stands) {
    for (final stand in _stands) {
      stand.lines.listen(_lines.add);
    }
  }

  final List<NearbyStand> _stands;
  final _lines = StreamController<NearbyLine>();

  @override
  Stream<NearbyLine> get lines => _lines.stream;

  @override
  Future<void> show(NearbyTable table) =>
      Future.wait([for (final stand in _stands) stand.show(table)]);

  @override
  Future<void> close() async {
    unawaited(_lines.close());
    await Future.wait([for (final stand in _stands) stand.close()]);
  }
}
