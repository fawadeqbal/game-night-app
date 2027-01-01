import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/bluff/bluff_bar.dart';
import 'package:game_night/features/play/bluff/bluff_board.dart';
import 'package:game_night/features/play/bluff/bluff_how_to.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart'
    show
        CardColors,
        CardLine,
        GameColors,
        RuleStep,
        ScoreTone,
        SeatInfo,
        TurnColor;
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Bluff on the play screen.
final class BluffGame implements CutInGame {
  const BluffGame();

  static const _engine = BluffEngine();

  static BluffState stateOf(PlayTable table) =>
      _engine.read(table.view.snapshot);

  @override
  BluffEngine get engine => _engine;

  @override
  String get moveKind => 'roll';

  @override
  bool get isThrown => false;

  @override
  bool isThrow(RoomSnapshot snapshot) => isThrown;

  /// Anyone may call a bluff until someone else plays.
  @override
  bool mayCutIn(RoomSnapshot snapshot, int seat) =>
      _engine.read(snapshot).mayCall(seat);

  @override
  Duration timeFor(RoomEvent move, {bool isReplay = false}) =>
      PileFilm(BluffEvent.fromMap(move.data)).total;

  @override
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  }) => moves.playCards(roomId, (move! as BluffMove).toMap(), seen: seen);

  @override
  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words) {
    final state = stateOf(table);
    final cards = state.at(player.seat)?.cards ?? 0;
    return (
      line: words.crdCount(cards),
      progress: 1 - (cards / _full(state)).clamp(0, 1),
      look: player.forfeited
          ? SeatLook.out
          : player.seat == state.turn
          ? SeatLook.active
          : SeatLook.waiting,
      marker: null,
    );
  }

  /// What everyone begins with.
  static int _full(BluffState state) =>
      PlayingCard.pack.length ~/ (state.seats.isEmpty ? 1 : state.seats.length);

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

  /// Who has the fewest cards first.
  static List<ScoreNote> _notes(RoomSnapshot snapshot, AppLocalizations words) {
    final order = [..._engine.read(snapshot).seats]
      ..sort((a, b) => a.cards.compareTo(b.cards));
    return [
      for (final seat in order)
        for (final player in snapshot.players)
          if (player.seat == seat.seat)
            (
              player: player,
              score: seat.cards,
              detail: words.crdCount(seat.cards),
              parts: [
                (
                  words.blfRightOf(
                    '${seat.tally.right}',
                    '${seat.tally.calls}',
                  ),
                  ScoreTone.plain,
                ),
                (words.blfCaught('${seat.tally.caught}'), ScoreTone.plain),
              ],
            ),
    ];
  }

  @override
  PlayerCard card(
    GameRecord record,
    GameRecordPlayer player,
    AppLocalizations words,
  ) {
    final BluffTally(:plays, :calls, :right, :caught) = BluffTally.read({
      'results': player.results,
    });
    return (
      title: words.cardHowPlayed,
      stats: [
        ('$plays', words.cardPlays),
        ('$right/$calls', words.cardRightCalls),
        ('$caught', words.cardCaught),
      ],
      lines: [
        CardLine(
          steps: [words.crdCount(player.score)],
          note: words.cardLeftOver,
        ),
      ],
    );
  }

  @override
  CardRounds? rounds(GameRecord record, AppLocalizations words) => null;

  @override
  String? why(
    RoomSnapshot snapshot,
    GameOutcome outcome,
    AppLocalizations words,
  ) => words.sentence(words.blfNoCards);

  @override
  List<RuleStep> howTo(GameRules rules, AppLocalizations words) =>
      bluffHowTo(rules as BluffRules, words);

  @override
  String titleOf(GameRules rules, AppLocalizations words) => words.gameBluff;

  @override
  Widget get backdrop => const FeltTable();

  @override
  Color backdropColor(GameColors colors) => colors.felt;

  @override
  Widget chip(PlayTable table) => BluffRound(table);

  @override
  Widget? players(
    BuildContext context,
    PlayTable table,
    List<SeatInfo> seats,
  ) => null;

  @override
  double get beside => 0;

  @override
  Widget board(PlayTable table) => BluffBoard(table);

  @override
  Widget left(PlayTable table) => BluffMine(table);

  @override
  Widget center(PlayTable table) => BluffHint(table);
}
