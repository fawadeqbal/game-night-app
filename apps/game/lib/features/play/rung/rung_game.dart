import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/cards/trick_board.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/rung/rung_bar.dart';
import 'package:game_night/features/play/rung/rung_board.dart';
import 'package:game_night/features/play/rung/rung_card.dart';
import 'package:game_night/features/play/rung/rung_how_to.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart'
    show CardColors, GameColors, RuleStep, ScoreTone, SeatInfo, TurnColor;
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Rung on the play screen.
final class RungGame implements PlayGame {
  const RungGame();

  static const _engine = RungEngine();

  static RungState stateOf(PlayTable table) =>
      _engine.read(table.view.snapshot);

  @override
  RungEngine get engine => _engine;

  @override
  String get moveKind => 'roll';

  @override
  bool get isThrown => false;

  @override
  bool isThrow(RoomSnapshot snapshot) => isThrown;

  @override
  Duration timeFor(RoomEvent move, {bool isReplay = false}) =>
      TrickBoard.filmOf(RungBoard.moveOf(move)).total;

  @override
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  }) => moves.playCards(roomId, (move! as RungMove).toMap(), seen: seen);

  @override
  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words) {
    final state = stateOf(table);
    final own = state.at(player.seat)?.own ?? 0;
    return (
      line: player.forfeited
          ? words.crdGone
          : player.seat == state.turn && state.trumps == null
          ? words.rngIsChoosing
          : words.crdTricks(own),
      progress: own / RungState.toWin,
      look: player.forfeited
          ? SeatLook.out
          : player.seat == state.turn
          ? SeatLook.active
          : SeatLook.waiting,
      marker: null,
    );
  }

  @override
  TurnColor turnColor(PlayTable table, RoomPlayer player) =>
      TurnColor(CardColors.teams[RungState.teamOf(player.seat)]);

  @override
  int? goalOf(GameRules rules) => switch ((rules as RungRules).target) {
    0 => RungState.handSize,
    final points => points,
  };

  @override
  List<ScoreNote> scores(PlayTable table, AppLocalizations words) =>
      _notes(table.view.snapshot, words);

  @override
  List<ScoreNote> results(RoomSnapshot snapshot, AppLocalizations words) =>
      _notes(snapshot, words);

  /// The score is their team's, and below it what their own cards took.
  static List<ScoreNote> _notes(RoomSnapshot snapshot, AppLocalizations words) {
    final state = _engine.read(snapshot);
    return [
      for (final player in snapshot.players)
        (
          player: player,
          score: player.score,
          detail: words.crdOwnTricks(_ownOf(state.at(player.seat))),
          parts: const <(String, ScoreTone)>[],
        ),
    ];
  }

  static int _ownOf(RungSeat? seat) => seat == null
      ? 0
      : seat.hands.fold(seat.own, (sum, hand) => sum + hand.own);

  @override
  PlayerCard card(
    GameRecord record,
    GameRecordPlayer player,
    AppLocalizations words,
  ) => rungCard(player, words);

  @override
  CardRounds? rounds(GameRecord record, AppLocalizations words) =>
      rungRounds(record, words);

  @override
  String? why(
    RoomSnapshot snapshot,
    GameOutcome outcome,
    AppLocalizations words,
  ) {
    final hands = RungHand.listOf(
      snapshot.players.firstOrNull?.state['results'],
    );
    final last = hands.lastOrNull;
    if (last == null) return null;
    final top = outcome.sides.firstOrNull;
    final rules = snapshot.room.rules as RungRules;
    if (rules.target > 0 && top != null && outcome.sides.length > 1) {
      return words.rngWhyPoints('${top.score}', '${outcome.sides[1].score}');
    }
    final RungHand(:won, :winner, :isKot) = last;
    return isKot
        ? words.rngWhyKot('${won[winner]}')
        : words.rngWhy('${won[winner]}', '${won[1 - winner]}');
  }

  @override
  List<RuleStep> howTo(GameRules rules, AppLocalizations words) =>
      rungHowTo(rules as RungRules, words);

  @override
  String titleOf(GameRules rules, AppLocalizations words) => [
    words.gameRung,
    if ((rules as RungRules).isDouble) words.rngDouble else words.rngSingle,
  ].join(' · ');

  @override
  Widget get backdrop => const FeltTable();

  @override
  Color backdropColor(GameColors colors) => colors.felt;

  @override
  Widget chip(PlayTable table) => RungTally(table);

  @override
  Widget? players(
    BuildContext context,
    PlayTable table,
    List<SeatInfo> seats,
  ) => null;

  @override
  double get beside => 0;

  @override
  Widget board(PlayTable table) => RungBoard(table);

  @override
  Widget left(PlayTable table) => RungTrumps(table);

  @override
  Widget center(PlayTable table) => RungHint(table);
}
