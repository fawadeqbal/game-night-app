import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/call_break/call_break_bar.dart';
import 'package:game_night/features/play/call_break/call_break_board.dart';
import 'package:game_night/features/play/call_break/call_break_card.dart';
import 'package:game_night/features/play/call_break/call_break_how_to.dart';
import 'package:game_night/features/play/cards/trick_board.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart'
    show CardColors, GameColors, RuleStep, ScoreTone, SeatInfo, TurnColor;
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Call Break on the play screen.
final class CallBreakGame implements PlayGame {
  const CallBreakGame();

  static const _engine = CallBreakEngine();

  static CallBreakState stateOf(PlayTable table) =>
      _engine.read(table.view.snapshot);

  @override
  CallBreakEngine get engine => _engine;

  @override
  String get moveKind => 'roll';

  @override
  bool get isThrown => false;

  @override
  bool isThrow(RoomSnapshot snapshot) => isThrown;

  @override
  Duration timeFor(RoomEvent move, {bool isReplay = false}) =>
      TrickBoard.filmOf(CallBreakBoard.moveOf(move)).total;

  @override
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  }) => moves.playCards(roomId, (move! as CallBreakMove).toMap(), seen: seen);

  @override
  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words) {
    final state = stateOf(table);
    final bid = state.bids[player.seat];
    final won = state.won[player.seat];
    return (
      line: player.forfeited
          ? words.crdGone
          : bid == null
          ? player.seat == state.turn
                ? words.cbrIsCalling
                : '–'
          : '$won/$bid',
      progress: bid == null ? 0 : won / bid,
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
      TurnColor(CardColors.seats[player.seat % CardColors.seats.length]);

  @override
  int? goalOf(GameRules rules) => null;

  @override
  List<ScoreNote> scores(PlayTable table, AppLocalizations words) =>
      _notes(table.view.snapshot, words);

  @override
  List<ScoreNote> results(RoomSnapshot snapshot, AppLocalizations words) =>
      _notes(snapshot, words);

  /// The best first, with what every hand gave.
  static List<ScoreNote> _notes(RoomSnapshot snapshot, AppLocalizations words) {
    final state = _engine.read(snapshot);
    final order = [...snapshot.players]
      ..sort((a, b) => b.score.compareTo(a.score));
    return [
      for (final player in order)
        if (state.at(player.seat)?.hands ?? const <CallBreakHand>[]
            case final hands)
          (
            player: player,
            score: player.score,
            detail: words.cbrMadeOf(
              '${hands.where((hand) => hand.isMade).length}',
              '${hands.length}',
            ),
            parts: [
              for (final hand in hands)
                (
                  '${hand.won}/${hand.bid}',
                  hand.isMade ? ScoreTone.plain : ScoreTone.lost,
                ),
            ],
          ),
    ];
  }

  @override
  PlayerCard card(
    GameRecord record,
    GameRecordPlayer player,
    AppLocalizations words,
  ) => callBreakCard(player, words);

  @override
  CardRounds? rounds(GameRecord record, AppLocalizations words) =>
      callBreakRounds(record, words);

  @override
  String? why(
    RoomSnapshot snapshot,
    GameOutcome outcome,
    AppLocalizations words,
  ) => null;

  @override
  List<RuleStep> howTo(GameRules rules, AppLocalizations words) =>
      callBreakHowTo(rules as CallBreakRules, words);

  @override
  String titleOf(GameRules rules, AppLocalizations words) => [
    words.gameCallBreak,
    words.sumHands((rules as CallBreakRules).hands),
  ].join(' · ');

  @override
  Widget get backdrop => const FeltTable();

  @override
  Color backdropColor(GameColors colors) => colors.felt;

  @override
  Widget chip(PlayTable table) => CallBreakTally(table);

  @override
  Widget? players(
    BuildContext context,
    PlayTable table,
    List<SeatInfo> seats,
  ) => null;

  @override
  double get beside => 0;

  @override
  Widget board(PlayTable table) => CallBreakBoard(table);

  @override
  Widget left(PlayTable table) => CallBreakMine(table);

  @override
  Widget center(PlayTable table) => CallBreakHint(table);
}
