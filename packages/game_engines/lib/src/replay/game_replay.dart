import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/src/archery/archery_engine.dart';
import 'package:gn_game_engines/src/archery/archery_event.dart';
import 'package:gn_game_engines/src/carrom/carrom_engine.dart';
import 'package:gn_game_engines/src/carrom/carrom_event.dart';
import 'package:gn_game_engines/src/double_six/double_six_engine.dart';
import 'package:gn_game_engines/src/double_six/double_six_roll.dart';
import 'package:gn_game_engines/src/double_six/double_six_state.dart';
import 'package:gn_game_engines/src/game_engine.dart';
import 'package:gn_game_engines/src/kat/kat_engine.dart';
import 'package:gn_game_engines/src/kat/kat_position.dart';
import 'package:gn_game_engines/src/replay/saved_moves.dart';

/// One move of a game that is played back.
typedef ReplayStep = ({
  /// The board it was made on.
  RoomSnapshot before,

  /// The move, as the players' phones got it.
  RoomEvent event,
  RoomSnapshot after,

  /// What happened since the move before it.
  List<ReplayNote> notes,
});

/// Something that wasn't a move.
typedef ReplayNote = ({ReplayNoteKind kind, String name});

enum ReplayNoteKind { left, wasAway, skipped }

/// A finished game, step by step. The saved moves go through the engine, so a
/// board shows a replay as it shows the game itself.
final class GameReplay {
  const GameReplay._({
    required this.start,
    required this.steps,
    required this.end,
  });

  /// Null when [record] can't be played back: it is from before moves were
  /// saved, or they don't make sense to [engine].
  static GameReplay? of(
    GameRecord record,
    GameEngine<GameState, Object?> engine,
  ) {
    for (final saved in SavedMoves.of(record)) {
      final replay = _Player(record, engine).play(saved);
      if (replay != null) return replay;
    }
    return null;
  }

  /// Before anyone played.
  final RoomSnapshot start;
  final List<ReplayStep> steps;

  /// The game as it ended.
  final RoomSnapshot end;
}

/// Plays saved moves through the engine.
final class _Player {
  _Player(this.record, this.engine);

  final GameRecord record;
  final GameEngine<GameState, Object?> engine;

  GameReplay? play(SavedMoves saved) {
    final start = _start(saved);
    final steps = <ReplayStep>[];
    var now = start;
    var notes = <ReplayNote>[];
    for (final entry in saved.entries(() => now.room.turnSeat)) {
      final player = now.players
          .where((player) => player.seat == entry.seat)
          .firstOrNull;
      if (player == null) continue;
      final name = entry.data['name'] as String? ?? player.name;
      switch (entry.kind) {
        case SavedKind.left:
          final isAway = entry.data['why'] == 'away';
          notes.add((
            kind: isAway ? ReplayNoteKind.wasAway : ReplayNoteKind.left,
            name: name,
          ));
          now = now.copyWith(
            players: [
              for (final one in now.players)
                one.seat == entry.seat ? one.copyWith(forfeited: true) : one,
            ],
          );
        case SavedKind.skipped:
          notes.add((kind: ReplayNoteKind.skipped, name: name));
        case SavedKind.move:
          final before = _ready(now, entry);
          final Played<GameState> played;
          try {
            played = _played(before, entry);
          } on Object {
            // Better the start of a game than nothing at all.
            return steps.isEmpty || saved.isGuess ? null : _made(start, steps);
          }
          final event = RoomEvent(
            id: steps.length + 1,
            kind: 'roll',
            round: record.round,
            at: record.finishedAt,
            userId: player.userId,
            seat: entry.seat,
            data: {...played.event, ...entry.data, 'name': name},
          );
          now = _write(played.state, before).copyWith(lastMove: event);
          steps.add((before: before, event: event, after: now, notes: notes));
          notes = [];
      }
      if (now.room.turnSeat == null) break;
    }
    return steps.isEmpty ? null : _made(start, steps);
  }

  GameReplay _made(RoomSnapshot start, List<ReplayStep> steps) {
    final last = steps.last.after;
    return GameReplay._(
      start: start,
      steps: steps,
      end: last.copyWith(
        room: last.room.copyWith(status: RoomStatus.finished, turnSeat: null),
      ),
    );
  }

  /// Everyone who sat down, also who left before the end and isn't in the
  /// result any more.
  RoomSnapshot _start(SavedMoves saved) {
    final names = {
      for (final player in record.players)
        player.seat: (player.userId, player.name),
    };
    for (final (:seat, :userId, :name) in saved.people) {
      names.putIfAbsent(seat, () => (userId ?? 'gone:$seat', name ?? ''));
    }
    final players = [
      for (final MapEntry(key: seat, value: (userId, name)) in names.entries)
        RoomPlayer(userId: userId, name: name, seat: seat),
    ]..sort((a, b) => a.seat - b.seat);
    final empty = RoomSnapshot(
      room: Room(
        id: record.id,
        code: '',
        game: record.game,
        name: record.roomName,
        hostId: players.first.userId,
        rules: record.rules,
        status: RoomStatus.playing,
        kind: RoomKind.casual,
        round: record.round,
        maxPlayers: players.length,
        turnSeat: saved.first ?? players.first.seat,
        updatedAt: record.finishedAt,
      ),
      players: players,
    );
    return _write(_opening(empty, saved), empty);
  }

  GameState _opening(RoomSnapshot empty, SavedMoves saved) {
    if ((engine, record.rules) case (
      final CarromEngine carrom,
      final CarromRules rules,
    )) {
      final first = saved
          .entries(() => null)
          .firstWhere((entry) => entry.data['next'] != null);
      return carrom.openingOf(
        rules,
        empty.players.map((player) => player.seat),
        breaker: empty.room.turnSeat!,
        isOld: !CarromEvent.hasLaw(first.data),
      );
    }
    return engine.read(
      engine is ArcheryEngine
          ? empty.copyWith(
              room: empty.room.copyWith(state: {'f': empty.room.turnSeat}),
            )
          : empty,
    );
  }

  /// Only those who still play count for the engine.
  GameState _read(RoomSnapshot now) => engine.read(
    now.copyWith(
      players: [
        for (final player in now.players)
          if (!player.forfeited) player,
      ],
    ),
  );

  RoomSnapshot _write(GameState state, RoomSnapshot now) =>
      engine.write(state, now);

  /// [now] with the turn at who made the move, and without a roll that they
  /// bought off.
  RoomSnapshot _ready(RoomSnapshot now, SavedEntry entry) {
    if (engine case final DoubleSixEngine dice) {
      final turned = now.copyWith(
        room: now.room.copyWith(turnSeat: entry.seat),
      );
      final state = _read(turned) as DoubleSixState;
      final results = state.at(entry.seat)?.results ?? const [];
      if (results.isEmpty || entry.data['done'] == null) return turned;
      final roll = DoubleSixRoll.fromMap(entry.data);
      final expected = results.length + (roll.value == null ? 0 : 1);
      return roll.done == expected - 1
          ? dice.write(state.withoutLastOf(entry.seat), turned)
          : turned;
    }
    if (engine is ArcheryEngine) {
      // Every arrow is saved with the wind and the sway it had.
      final ArcheryEvent(:air, :number, :arrow) = ArcheryEvent.fromMap(
        entry.data,
      );
      return now.copyWith(
        room: now.room.copyWith(
          turnSeat: entry.seat,
          state: {
            ...now.room.state,
            ...air.toMap(),
            'r': arrow.round,
            'a': number,
          },
        ),
      );
    }
    // In Kat the position says whose turn it is.
    return engine is KatEngine
        ? now
        : now.copyWith(room: now.room.copyWith(turnSeat: entry.seat));
  }

  Played<GameState> _played(RoomSnapshot before, SavedEntry entry) {
    if (engine case final CarromEngine carrom) {
      return carrom.retell(carrom.read(before), entry.data);
    }
    final state = _read(before);
    final move = engine.readMove(entry.data);
    if (move != null) return engine.play(state, move);
    if (engine case final KatEngine kat when entry.data['end'] != null) {
      // Given up, or a draw the players agreed on.
      final katState = kat.read(before);
      final winner = KatSide.of(entry.data['win']);
      return kat.conclude(
        katState,
        gaveUp: winner == null ? null : katState.seatOf(winner.other),
      );
    }
    throw const IllegalMove('not a move');
  }
}
