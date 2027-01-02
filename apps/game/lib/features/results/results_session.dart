import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Who won the pot of a table, and how much each of them got.
typedef PotResult = ({int pot, int each, List<String> names});

/// A finished game in a room.
@immutable
final class GameResult {
  const GameResult({
    required this.snapshot,
    required this.outcome,
    required this.gone,
    this.record,
    this.pot,
    this.isNew = false,
    this.local,
    this.took,
  });

  /// The room as it is now, with everyone who played in it, also those who
  /// have left since.
  final RoomSnapshot snapshot;
  final GameOutcome outcome;

  /// Who has left the room after the game.
  final Set<String> gone;

  /// The game as history keeps it. Null until it is known.
  final GameRecord? record;
  final PotResult? pot;

  /// It ended while this phone was watching, so it is worth a cheer.
  final bool isNew;

  /// It was played on this phone alone, and how. Null for a game in a room.
  final LocalMode? local;

  /// How long it took, when history doesn't say.
  final Duration? took;

  Room get room => snapshot.room;

  /// The same, as someone who didn't play sees it.
  GameResult get told => GameResult(
    snapshot: snapshot,
    outcome: outcome.told,
    gone: gone,
    record: record,
    local: local,
  );

  /// A draw of Tic tac toe, where everyone only got back what they put in.
  /// Draws are too common there to cheer about.
  bool get isPotBack =>
      room.game == GameKind.ticTacToe && (pot?.names.length ?? 0) > 1;

  /// What this player got of the pot. Zero when it went to others, or back to
  /// everyone.
  int get winnings {
    final (pot, mine) = (this.pot, outcome.mine);
    if (pot == null || mine == null || mine.place != 1 || isPotBack) return 0;
    final isMine = mine.players.any(
      (player) => pot.names.contains(player.name),
    );
    return isMine ? pot.each : 0;
  }

  /// How long it took, a minute at least.
  int? get minutes => record?.minutes ?? minutesIn(took);
}

/// The game a room just finished. Null while it isn't over. It follows the
/// room from the start, so it knows who was there.
final resultProvider = NotifierProvider.autoDispose
    .family<ResultSession, GameResult?, String>(ResultSession.new);

final class ResultSession extends Notifier<GameResult?> {
  ResultSession(this.code);

  final String code;

  int? _round;

  /// Everyone who was seen in this game, by id.
  final _players = <String, RoomPlayer>{};
  bool _sawIt = false;
  bool _isAsking = false;
  GameRecord? _record;
  PotResult? _pot;
  bool _isPaid = false;

  /// True once for every game that paid this player from its pot.
  bool takeWinnings() {
    final result = state;
    if (_isPaid || result == null || !result.isNew || result.winnings == 0) {
      return false;
    }
    return _isPaid = true;
  }

  @override
  GameResult? build() {
    final updates = ref.watch(roomProvider(code).notifier).updates.listen((
      update,
    ) {
      if (update case RoomHappened(:final event) when event.kind == 'pot') {
        _onPot(event);
      }
    });
    ref
      ..onDispose(() => unawaited(updates.cancel()))
      ..listen(roomProvider(code).select((room) => room.snapshot), (_, now) {
        if (now != null) state = _follow(now);
      });
    final snapshot = ref.read(roomProvider(code)).snapshot;
    return snapshot == null ? null : _follow(snapshot);
  }

  GameResult? _follow(RoomSnapshot snapshot) {
    final room = snapshot.room;
    if (_round != room.round) {
      _round = room.round;
      _players.clear();
      _sawIt = false;
      _record = null;
      _pot = null;
      _isPaid = false;
    }
    if (room.status == RoomStatus.lobby) return null;
    for (final player in snapshot.players) {
      _players[player.userId] = player;
    }
    if (room.status == RoomStatus.playing) {
      _sawIt = true;
      return null;
    }
    final isNearby = ref.read(roomLineProvider(code)).isNearby;
    if (_record == null && !isNearby) unawaited(_askRecord(room));
    return _resultOf(snapshot);
  }

  GameResult _resultOf(RoomSnapshot snapshot) {
    final here = {for (final player in snapshot.players) player.userId};
    final everyone = [
      ..._players.values,
      // Left before this phone first saw the room.
      for (final player in _record?.players ?? const <GameRecordPlayer>[])
        if (!_players.containsKey(player.userId))
          RoomPlayer(
            userId: player.userId,
            name: player.name,
            seat: player.seat,
            score: player.score,
            forfeited: player.hasLeft,
            state: {
              'results': player.results,
              if (_hasPlaces(snapshot.room.game) && !player.hasLeft)
                'place': player.rank,
            },
          ),
    ]..sort((a, b) => a.seat - b.seat);
    final all = snapshot.copyWith(players: everyone);
    return GameResult(
      snapshot: all,
      outcome: GameOutcome.ofRoom(all, userId: ref.read(accountProvider)?.id),
      gone: {
        for (final player in everyone)
          if (!here.contains(player.userId)) player.userId,
      },
      record: _record,
      pot: _pot,
      isNew: _sawIt,
    );
  }

  /// A better score doesn't mean a better place there.
  static bool _hasPlaces(GameKind game) =>
      game == GameKind.snakes ||
      game == GameKind.bluff ||
      game == GameKind.archery;

  /// Asked again with the next reading of the room when it doesn't come.
  Future<void> _askRecord(Room room) async {
    if (_isAsking) return;
    _isAsking = true;
    final history = ref.read(servicesProvider).history;
    final result = await history.ofRoom(room.id, round: room.round);
    _isAsking = false;
    if (!ref.mounted || _round != room.round) return;
    _record = result.valueOrNull;
    if (_record != null) _tell();
  }

  void _onPot(RoomEvent event) {
    if (event.round != _round) return;
    final data = event.data;
    final pot = (data['pot'] as num?)?.toInt() ?? 0;
    _pot = (
      pot: pot,
      each: (data['each'] as num?)?.toInt() ?? pot,
      names: [for (final name in data['names'] as List? ?? const []) '$name'],
    );
    _tell();
  }

  void _tell() {
    final snapshot = ref.read(roomProvider(code)).snapshot;
    if (snapshot?.room.status == RoomStatus.finished) {
      state = _resultOf(snapshot!);
    }
  }
}
