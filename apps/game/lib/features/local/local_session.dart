import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/local/local_save.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/local/thinking.dart'
    if (dart.library.js_interop) 'package:game_night/features/local/thinking_web.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_view.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What dice and computer players go by. Tests put in their own.
final chanceProvider = Provider<Random>((_) => Random.secure());

/// Works out a computer player's move away from the screen, which would stand
/// still for a moment otherwise.
final thinkerProvider = Provider<Thinker>((_) => thinkApart);

typedef Thinker = Future<Object?> Function(Thought thought);

/// The game on this phone at the table that was set.
final localPlayProvider = NotifierProvider.autoDispose<LocalSession, PlayView>(
  LocalSession.new,
);

/// How it ended. Null while it goes on.
final localResultProvider = Provider.autoDispose<GameResult?>((ref) {
  final view = ref.watch(localPlayProvider);
  if (view.room.status != RoomStatus.finished) return null;
  final mode = ref.watch(localTableProvider)!.mode;
  return GameResult(
    snapshot: view.snapshot,
    outcome: GameOutcome.ofRoom(
      view.snapshot,
      userId: mode == LocalMode.computer
          ? view.snapshot.players.first.userId
          : null,
    ),
    gone: const {},
    local: mode,
    took: ref.read(localPlayProvider.notifier).took,
    isNew: true,
  );
});

/// Plays a game with this phone as the referee. It goes by the same rules and
/// shows the same moves as a room on the server, so every screen can't tell
/// the difference.
final class LocalSession extends Notifier<PlayView> {
  /// The dice are in the air this long before it is known what they land on.
  static const _spin = Duration(milliseconds: 450);
  static const _computerSpin = Duration(milliseconds: 650);

  /// A computer player thinks a moment, so it feels like a person.
  static const _shortestThought = 700;
  static const _thoughtSpread = 700;

  /// The player may want to go first, such as to call a bluff.
  static const _timeToCutIn = 1400;

  late LocalTable _table;

  /// Who won the toss for the first break in carrom, by seat. From then on
  /// they take turns.
  int _toss = 0;
  Timer? _coming;

  /// What the player asked for while a move was being shown.
  Settling? _ending;
  int _moves = 0;

  /// Nobody goes on with it: what was still coming is not kept either.
  bool _isAbandoned = false;
  late DateTime _startedAt;

  /// How long it was played for before it was left the last time.
  Duration _before = Duration.zero;

  Random get _chance => ref.read(chanceProvider);
  PlayGame get _game => playGames[_table.rules.game]!;
  LocalSaves get _saves => ref.read(localSavesProvider.notifier);
  DateTime get _now => ref.read(servicesProvider).clock.now();

  /// How long this game has lasted.
  Duration get took => _before + _now.difference(_startedAt);

  @override
  PlayView build() {
    _table = ref.watch(localTableProvider)!;
    _toss = _table.rules is CarromRules
        ? _chance.nextInt(_table.players.length)
        : 0;
    _isAbandoned = false;
    ref.onDispose(() => _coming?.cancel());
    final save = _saves.find(_table.mode, _table.rules.game);
    // A new game sits down to a new table, even with the same rules.
    return save != null && identical(save.table, _table)
        ? _carryOn(save)
        : _start(round: 1);
  }

  /// From where a game was left.
  PlayView _carryOn(LocalSave save) {
    final LocalSave(:snapshot, :took) = save;
    _startedAt = _now;
    _before = took;
    _moves = snapshot.lastMove?.id ?? 0;
    final player = snapshot.turnPlayer;
    if (player != null && LocalTable.isBot(player.userId)) {
      _letComputerPlay(snapshot);
    }
    return PlayView(snapshot: snapshot, last: snapshot.lastMove);
  }

  /// The same players and rules once more.
  void playAgain() {
    _coming?.cancel();
    _ending = null;
    state = _start(round: state.room.round + 1);
  }

  PlayView _start({required int round}) {
    _startedAt = _now;
    _before = Duration.zero;
    final LocalTable(:rules, :players) = _table;
    final engine = _game.engine;
    final empty = _table.room(round: round, at: _startedAt);
    var start = engine.start(rules, players.length, round: round + _toss);
    if (engine case final CardEngine<GameState, Object?> dealer) {
      start = dealer.deal(start, _chance);
    }
    final first = engine.write(start, empty);
    if (LocalTable.isBot(first.turnPlayer!.userId)) _letComputerPlay(first);
    return PlayView(snapshot: first);
  }

  /// Plays a move for whoever's turn it is. A tap at any other time, or while
  /// the computer plays, does nothing at all.
  void play([Object? move]) {
    final player = state.snapshot.turnPlayer;
    if (player == null || !state.canPlay(player.userId)) return;
    if (LocalTable.isBot(player.userId)) return;
    ref.read(cueProvider)(move == null ? Cue.roll : Cue.send);
    move == null ? _throw(_spin) : _play(move);
  }

  /// The player goes while a computer player is on turn, in a game that allows
  /// it. That one thinks again after it.
  void cutIn(Object move) {
    final game = _game;
    if (game is! CutInGame || !state.hasStarted || state.isLocked) return;
    final seat = state.snapshot.players.first.seat;
    if (!game.mayCutIn(state.snapshot, seat)) return;
    _coming?.cancel();
    ref.read(cueProvider)(Cue.send);
    final snapshot = state.snapshot;
    state = PlayView(
      snapshot: snapshot.copyWith(room: snapshot.room.copyWith(turnSeat: seat)),
      last: state.last,
    );
    _play(move);
  }

  void _throw(Duration spin) {
    state = PlayView(
      snapshot: state.snapshot,
      last: state.last,
      isThrowing: true,
      isLocked: true,
    );
    _coming = Timer(
      spin,
      () => _play(
        _game.engine.choose(
          _game.engine.read(state.snapshot),
          _chance,
          level: _table.level,
        ),
      ),
    );
  }

  void _play(Object? move) {
    final before = state.snapshot;
    final engine = _game.engine;
    final now = engine.read(before);
    if (engine.allows(now, move)) _show(engine.play(now, move));
  }

  /// Ends the game by itself. Against the computer the player gives up,
  /// whoever's turn it is; on one phone it is the player on turn.
  void settle(Settling what) {
    // First the move that is crossing the board gets there.
    if (state.isShowing) {
      _ending = what;
    } else {
      _conclude(what);
    }
  }

  /// Ends the game with no result, as if it was never begun.
  void abandon() {
    _isAbandoned = true;
    _coming?.cancel();
    _saves.drop(_table.mode, _table.rules.game);
  }

  void _conclude(Settling what) {
    final game = _game;
    if (game is! SettledGame) return;
    final snapshot = state.snapshot;
    final player = _table.mode == LocalMode.computer
        ? snapshot.players.first
        : snapshot.turnPlayer;
    _coming?.cancel();
    _show(
      game.conclude(
        snapshot,
        gaveUp: what == Settling.resign ? player?.seat : null,
      ),
    );
  }

  void _show(Played<GameState> played) {
    if (_isAbandoned) return;
    final before = state.snapshot;
    final player = before.turnPlayer!;
    final event = RoomEvent(
      id: ++_moves,
      kind: _game.moveKind,
      round: before.room.round,
      at: _now,
      userId: player.userId,
      seat: player.seat,
      data: {'name': player.name, ...played.event},
    );
    state = PlayView(
      snapshot: before,
      last: event,
      isShowing: true,
      isLocked: true,
    );
    final after = _game.engine
        .write(played.state, before)
        .copyWith(lastMove: event);
    // At once: a roll nobody likes isn't undone by closing the app.
    after.room.status == RoomStatus.finished
        ? _saves.drop(_table.mode, _table.rules.game)
        : _saves.keep(
            LocalSave(
              table: _table,
              snapshot: after,
              savedAt: _now,
              took: took,
            ),
          );
    _coming = Timer(_game.timeFor(event), () => _settle(after, event));
  }

  /// The move has crossed the board: the game as it is after it.
  void _settle(RoomSnapshot after, RoomEvent event) {
    final before = state.room.turnSeat;
    state = PlayView(snapshot: after, last: event);
    final player = after.turnPlayer;
    final ending = _ending;
    _ending = null;
    if (player == null) return;
    if (ending != null) return _conclude(ending);
    if (LocalTable.isBot(player.userId)) {
      _letComputerPlay(after, isStill: player.seat == before);
    } else if (player.seat != before) {
      ref.read(cueProvider)(Cue.turn);
    }
  }

  /// [isStill] for a player who goes on, and needs less time to think.
  void _letComputerPlay(RoomSnapshot now, {bool isStill = false}) {
    final game = _game;
    final mayCutIn =
        game is CutInGame && game.mayCutIn(now, now.players.first.seat);
    final thought =
        (_shortestThought + _chance.nextInt(_thoughtSpread)) ~/
            (isStill ? 2 : 1) +
        (mayCutIn ? _timeToCutIn : 0);
    _coming = Timer(
      Duration(milliseconds: thought),
      _game.isThrow(now)
          ? () => _throw(_computerSpin)
          : () => unawaited(_playForComputer()),
    );
  }

  Future<void> _playForComputer() async {
    final snapshot = state.snapshot;
    final move = await ref.read(thinkerProvider)((
      engine: _game.engine,
      state: _game.engine.read(snapshot),
      level: _table.level,
      seed: _chance.nextInt(1 << 31),
    ));
    // The player may have ended the game or left it meanwhile.
    if (!ref.mounted || !identical(state.snapshot, snapshot)) return;
    if (!state.isShowing) _play(move);
  }
}
