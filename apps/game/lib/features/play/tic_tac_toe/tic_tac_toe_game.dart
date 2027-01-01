import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_bar.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_board_area.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_card.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_how_to.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart'
    show
        GameColors,
        PlayerStrip,
        RuleStep,
        ScoreTone,
        SeatInfo,
        TicTacToeColors,
        TurnColor;
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Tic tac toe on the play screen.
final class TicTacToeGame implements PlayGame {
  const TicTacToeGame();

  static const _engine = TicTacToeEngine();

  /// Who goes first marks five of the nine cells.
  static const _mostMarks = 5;

  static TicTacToeState stateOf(PlayTable table) =>
      _engine.read(table.view.snapshot);

  @override
  TicTacToeEngine get engine => _engine;

  @override
  String get moveKind => 'roll';

  @override
  bool get isThrown => false;

  @override
  bool isThrow(RoomSnapshot snapshot) => isThrown;

  @override
  Duration timeFor(RoomEvent move, {bool isReplay = false}) =>
      TicTacToeFilm.of(TicTacToeEvent.fromMap(move.data)).total;

  @override
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  }) => moves.markTicTacToe(roomId, (move! as TicTacToeMove).cell, seen: seen);

  @override
  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words) {
    final state = stateOf(table);
    final mark = state.markOf(player.seat);
    return (
      line: words.tttPlays(words.signOf(mark)),
      progress: _marksOf(state, mark) / _mostMarks,
      look: player.seat == state.turn
          ? SeatLook.active
          : player.forfeited
          ? SeatLook.out
          : SeatLook.waiting,
      marker: TicTacToeSign(mark),
    );
  }

  static int _marksOf(TicTacToeState state, TicTacToeMark mark) =>
      state.position.marks.where((one) => one == mark).length;

  @override
  TurnColor turnColor(PlayTable table, RoomPlayer player) =>
      colorOf(stateOf(table).markOf(player.seat));

  static TurnColor colorOf(TicTacToeMark mark) => TurnColor(
    mark == TicTacToeMark.x ? TicTacToeColors.x : TicTacToeColors.o,
  );

  @override
  int? goalOf(GameRules rules) => _mostMarks;

  @override
  List<ScoreNote> scores(PlayTable table, AppLocalizations words) {
    final state = stateOf(table);
    return _notes(
      table.view.snapshot,
      state,
      (seat) => words.tttPlays(words.signOf(state.markOf(seat))),
    );
  }

  @override
  List<ScoreNote> results(RoomSnapshot snapshot, AppLocalizations words) {
    final state = _engine.read(snapshot);
    final winner = state.position.winner;
    return _notes(
      snapshot,
      state,
      (seat) => winner == null
          ? state.position.isFull
                ? words.katDraw
                : words.tttPlays(words.signOf(state.markOf(seat)))
          : state.markOf(seat) == winner
          ? words.katWon
          : words.katLost,
    );
  }

  /// What counts is how many cells each marked: there are no points.
  static List<ScoreNote> _notes(
    RoomSnapshot snapshot,
    TicTacToeState state,
    String Function(int seat) detail,
  ) => [
    for (final player in snapshot.players)
      (
        player: player,
        score: _marksOf(state, state.markOf(player.seat)),
        detail: detail(player.seat),
        parts: const <(String, ScoreTone)>[],
      ),
  ];

  @override
  PlayerCard card(
    GameRecord record,
    GameRecordPlayer player,
    AppLocalizations words,
  ) => ticTacToeCard(player, words);

  @override
  CardRounds? rounds(GameRecord record, AppLocalizations words) => null;

  @override
  String? why(
    RoomSnapshot snapshot,
    GameOutcome outcome,
    AppLocalizations words,
  ) {
    final data = snapshot.lastMove?.data;
    if (!TicTacToeEvent.isIn(data)) return '';
    final end = TicTacToeEvent.fromMap(data!).end;
    return end == null ? '' : words.sentence(words.endsWith(end));
  }

  @override
  List<RuleStep> howTo(GameRules rules, AppLocalizations words) =>
      ticTacToeHowTo(rules as TicTacToeRules, words);

  @override
  String titleOf(GameRules rules, AppLocalizations words) =>
      words.gameTicTacToe;

  @override
  Widget get backdrop => const TicTacToeTable();

  @override
  Color backdropColor(GameColors colors) => colors.felt;

  @override
  Widget? chip(PlayTable table) => null;

  @override
  Widget players(BuildContext context, PlayTable table, List<SeatInfo> seats) =>
      PlayerStrip(seats: seats);

  @override
  double get beside => 0;

  @override
  Widget board(PlayTable table) => TicTacToeBoardArea(table);

  @override
  Widget left(PlayTable table) => TicTacToeMine(table);

  @override
  Widget center(PlayTable table) => TicTacToeHint(table);
}
