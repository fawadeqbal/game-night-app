import 'package:flutter/widgets.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/play/double_six/double_six_bar.dart';
import 'package:game_night/features/play/double_six/double_six_board.dart';
import 'package:game_night/features/play/double_six/double_six_card.dart';
import 'package:game_night/features/play/double_six/double_six_how_to.dart';
import 'package:game_night/features/play/double_six/double_six_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart'
    show
        GameColors,
        PageBackdrop,
        PlayerStrip,
        RuleStep,
        ScoreTone,
        SeatInfo,
        TurnColor;
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Double six on the play screen.
final class DoubleSixGame implements PlayGame {
  const DoubleSixGame();

  static const _engine = DoubleSixEngine();

  /// From the throw until the dice lie still.
  static const landing = Duration(milliseconds: 1080);

  /// Time to read what it means before the game goes on.
  static const _reading = Duration(milliseconds: 1000);
  static const _readingAgain = Duration(milliseconds: 700);

  static DoubleSixState stateOf(PlayTable table) =>
      _engine.read(table.view.snapshot);

  @override
  DoubleSixEngine get engine => _engine;

  @override
  String get moveKind => 'roll';

  @override
  bool get isThrown => true;

  @override
  bool isThrow(RoomSnapshot snapshot) => isThrown;

  @override
  Duration timeFor(RoomEvent move, {bool isReplay = false}) =>
      landing +
      (DoubleSixRoll.fromMap(move.data).outcome == DiceOutcome.again
          ? _readingAgain
          : _reading);

  @override
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  }) => moves.rollDoubleSix(roomId, seen: seen);

  @override
  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words) {
    final state = stateOf(table);
    final used = state.at(player.seat)?.used ?? 0;
    final isActive = player.seat == state.turn;
    final isOut =
        player.forfeited ||
        (state.superOver > 0 && !state.tied.contains(player.seat));
    final isDone =
        !isActive &&
        state.turn != null &&
        (state.superOver > 0 || player.seat < state.turn!);
    return (
      line: '${player.score}',
      progress: used / state.rules.results,
      look: isActive
          ? SeatLook.active
          : isOut
          ? SeatLook.out
          : isDone
          ? SeatLook.done
          : SeatLook.waiting,
      marker: null,
    );
  }

  @override
  TurnColor turnColor(PlayTable table, RoomPlayer player) =>
      TurnColor(PlayerAvatar.seatColor(player.seat));

  @override
  int? goalOf(GameRules rules) => null;

  @override
  List<ScoreNote> scores(PlayTable table, AppLocalizations words) {
    final state = stateOf(table);
    return _notes(
      table.view.snapshot,
      state,
      (seat) => _standing(state, seat, words),
    );
  }

  @override
  List<ScoreNote> results(RoomSnapshot snapshot, AppLocalizations words) =>
      _notes(snapshot, _engine.read(snapshot), (seat) {
        final cancelled = seat.results.where((r) => r.isCancelled).length;
        return '${words.rollsCount(seat.results.length)} · '
            '${words.cancelledCount('$cancelled')}';
      });

  @override
  PlayerCard card(
    GameRecord record,
    GameRecordPlayer player,
    AppLocalizations words,
  ) => doubleSixCard(record, player, words);

  @override
  CardRounds? rounds(GameRecord record, AppLocalizations words) =>
      doubleSixRounds(record, words);

  @override
  String? why(
    RoomSnapshot snapshot,
    GameOutcome outcome,
    AppLocalizations words,
  ) {
    final state = _engine.read(snapshot);
    final hadSuperOver = state.seats.any(
      (seat) => seat.results.any((result) => result.superOver > 0),
    );
    return hadSuperOver && !outcome.isTie
        ? words.whySuperOver('${state.topScore}')
        : null;
  }

  static List<ScoreNote> _notes(
    RoomSnapshot snapshot,
    DoubleSixState state,
    String Function(DoubleSixSeat seat) detail,
  ) => [
    for (final player in snapshot.players)
      if (state.at(player.seat) case final seat?)
        (
          player: player,
          score: player.score,
          detail: detail(seat),
          parts: [for (final result in seat.results) _part(result)],
        ),
  ];

  static (String, ScoreTone) _part(DiceResult result) => result.isCancelled
      ? (result.throws.map((dice) => dice.join('+')).join(' '), ScoreTone.lost)
      : (
          '${result.value}',
          result.superOver > 0
              ? ScoreTone.extra
              : result.throws.length > 1
              ? ScoreTone.gold
              : ScoreTone.plain,
        );

  String _standing(
    DoubleSixState state,
    DoubleSixSeat seat,
    AppLocalizations words,
  ) {
    final turn = state.turn;
    if (turn == seat.seat) {
      return words
          .goal(state.chase!, superOver: state.superOver)
          .replaceAll('*', '');
    }
    final isBefore = turn == null || seat.seat < turn;
    if (state.superOver > 0) {
      if (!state.tied.contains(seat.seat)) return words.extraOut;
      return isBefore ? words.extraRolled : words.extraWaiting;
    }
    return isBefore
        ? words.rollsDone('${seat.used}', '${state.rules.results}')
        : words.waitingTurn;
  }

  @override
  List<RuleStep> howTo(GameRules rules, AppLocalizations words) =>
      doubleSixHowTo(rules as DoubleSixRules, words);

  @override
  String titleOf(GameRules rules, AppLocalizations words) =>
      words.rulesLine(rules);

  @override
  Widget get backdrop => const PageBackdrop();

  @override
  Color backdropColor(GameColors colors) => colors.felt2;

  @override
  Widget? chip(PlayTable table) => null;

  @override
  Widget players(BuildContext context, PlayTable table, List<SeatInfo> seats) =>
      PlayerStrip(seats: seats);

  @override
  double get beside => 0;

  @override
  Widget board(PlayTable table) => DoubleSixBoard(table);

  @override
  Widget left(PlayTable table) => DoubleSixRolls(stateOf(table));

  @override
  Widget center(PlayTable table) => DoubleSixControl(table);
}
