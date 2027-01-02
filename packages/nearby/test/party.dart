import 'dart:async';
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_nearby/gn_nearby.dart';
import 'package:gn_nearby/testing.dart';
import 'package:test/test.dart';

final engines = GameEngines(const [
  DoubleSixEngine(),
  SnakesEngine(),
  KatEngine(),
  CarromEngine(),
  TicTacToeEngine(),
  ArcheryEngine(),
]);

final class _Clock implements Clock {
  _Clock(this._time, this._ahead);

  final FakeAsync _time;
  final Duration _ahead;

  @override
  DateTime now() => DateTime.utc(2026, 12, 22).add(_time.elapsed + _ahead);
}

/// Friends at a table, each with a phone of their own.
final class Party {
  Party(this.time, GameRules rules, {this.seed = 1}) {
    save = (
      snapshot: NearbyReferee.open(
        id: 'near-1',
        code: 'K7QX',
        name: "Ali's table",
        rules: rules,
        host: const RoomPlayer(userId: 'ali', name: 'Ali', seat: 0),
        at: DateTime.utc(2026, 12, 22),
      ),
      messages: const [],
      tokens: const {},
    );
    openAgain();
  }

  final FakeAsync time;
  final int seed;
  final air = PretendAir();
  final guests = <String, NearbyGuest>{};

  /// What each guest's phone kept.
  final tokens = <String, String>{};
  late NearbySave? save;
  late NearbyHost host;

  /// The app of the host starts, with what it kept.
  void openAgain() {
    host = NearbyHost(
      save!,
      engines: engines,
      clock: _Clock(time, Duration.zero),
      random: Random(seed),
      onSave: (now) => save = now,
    );
    final opened = host.open(run(air.host(host.table)).valueOrNull!);
    run(opened);
    time.flushMicrotasks();
  }

  T run<T>(Future<T> future) {
    late T value;
    var isDone = false;
    unawaited(
      future.then((it) {
        value = it;
        isDone = true;
      }),
    );
    time.flushMicrotasks();
    for (var waited = 0; !isDone && waited < 60; waited++) {
      time.elapse(const Duration(milliseconds: 500));
    }
    expect(isDone, isTrue, reason: 'It never ended');
    return value;
  }

  /// [name] opens the app and joins. Null when they are in.
  NearbyRefusal? come(
    String name, {
    String code = 'K7QX',
    bool hasToken = true,
    Duration ahead = Duration.zero,
  }) {
    final id = name.toLowerCase();
    final guest = NearbyGuest(
      userId: id,
      name: name,
      code: code,
      connect: () => air.join(host.table),
      clock: _Clock(time, ahead),
      token: hasToken ? tokens[id] : null,
      onToken: (token) => tokens[id] = token,
    );
    final result = run(guest.join());
    if (result case Ok(value: null)) {
      guests[id] = guest;
      return null;
    }
    return result.valueOrNull;
  }

  NearbySeat seat(String userId) => userId == 'ali' ? host : guests[userId]!;

  RoomSnapshot get room => host.snapshot!;

  Result<Object?> ask(
    String userId,
    NearbyAsk what, [
    Map<String, Object?> more = const {},
  ]) => run(seat(userId).ask(what, more));

  void start() => expect(ask('ali', NearbyAsk.start).isOk, isTrue);

  /// Whoever's turn it is plays, with what their own phone knows.
  Result<Map<String, Object?>> playOnce(Random chance) {
    final player = room.turnPlayer!;
    final mine = seat(player.userId);
    final moves = NearbyMoves(mine);
    final snapshot = mine.snapshot!;
    final engine = engines[snapshot.room.game]!;
    Object? choose() => engine.choose(engine.read(snapshot), chance);
    return run(switch (snapshot.room.game) {
      GameKind.doubleSix => moves.rollDoubleSix('', seen: _seen(snapshot)),
      GameKind.snakes => moves.rollSnakes('', seen: _seen(snapshot)),
      GameKind.kat => moves.moveKat('', {
        ...(choose()! as KatMove).toMap(),
        'from': _seen(snapshot),
      }),
      GameKind.carrom => moves.shootCarrom(
        '',
        (choose()! as CarromStroke).toShotMap(),
      ),
      GameKind.ticTacToe => moves.markTicTacToe(
        '',
        (choose()! as TicTacToeMove).cell,
        seen: _seen(snapshot),
      ),
      GameKind.archery => moves.shootArrow(
        '',
        ArcheryEvent.writeShot((choose()! as ArcheryMove).shot!),
        seen: _seen(snapshot),
      ),
      _ => throw UnsupportedError('Not on nearby phones'),
    });
  }

  static int _seen(RoomSnapshot snapshot) => snapshot.lastMove?.id ?? 0;
}
