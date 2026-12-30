import 'package:flutter/widgets.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/snakes/snakes_bar.dart';
import 'package:game_night/features/play/snakes/snakes_board.dart';
import 'package:game_night/features/play/snakes/snakes_card.dart';
import 'package:game_night/features/play/snakes/snakes_how_to.dart';
import 'package:game_night/features/play/snakes/snakes_words.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart'
    show GameColors, PlayerStrip, RuleStep, ScoreTone, SeatInfo, TurnColor;
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Snakes and ladders on the play screen.
final class SnakesGame implements PlayGame {
  const SnakesGame();

  static const _engine = SnakesEngine();

  /// From this many players, a card has room for the number only.
  static const _short = 4;

  static SnakesState stateOf(PlayTable table) =>
      _engine.read(table.view.snapshot);

  @override
  SnakesEngine get engine => _engine;

  @override
  String get moveKind => 'roll';

  @override
  bool get isThrown => true;

  @override
  bool isThrow(RoomSnapshot snapshot) => isThrown;

  @override
  Duration timeFor(RoomEvent move, {bool isReplay = false}) =>
      SnakesWalk.timeOf(SnakesRoll.fromMap(move.data));

  @override
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  }) => moves.rollSnakes(roomId, seen: seen);

  @override
  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words) {
    final state = stateOf(table);
    final seat = state.at(player.seat);
    final square = seat?.square ?? 0;
    final place = seat?.place;
    return (
      line: place == null
          ? table.view.snapshot.players.length < _short || square == 0
                ? words.squareOf(square)
                : '$square'
          : words.resultPlace(words.place(place)),
      progress: square / SnakesBoard.goal,
      look: player.seat == state.turn
          ? SeatLook.active
          : player.forfeited
          ? SeatLook.out
          : place != null && state.turn != null
          ? SeatLook.done
          : SeatLook.waiting,
      marker: PawnBadge(
        PlayerAvatar.seatColor(player.seat),
        isMine: table.isMe(player),
      ),
    );
  }

  @override
  TurnColor turnColor(PlayTable table, RoomPlayer player) =>
      TurnColor(PlayerAvatar.seatColor(player.seat));

  @override
  int? goalOf(GameRules rules) => SnakesBoard.goal;

  @override
  List<ScoreNote> scores(PlayTable table, AppLocalizations words) {
    final state = stateOf(table);
    // The race as it stands: those who are home, then the furthest.
    final order = [...state.seats]
      ..sort((a, b) {
        final byPlace = (a.place ?? 99).compareTo(b.place ?? 99);
        return byPlace != 0 ? byPlace : b.square.compareTo(a.square);
      });
    return _notes(
      table.view.snapshot,
      order,
      words,
      (seat) => switch (seat.place) {
        final place? => words.resultPlace(words.place(place)),
        null => words.snkOf100('${seat.square}'),
      },
    );
  }

  @override
  List<ScoreNote> results(RoomSnapshot snapshot, AppLocalizations words) =>
      _notes(
        snapshot,
        _engine.read(snapshot).seats,
        words,
        (seat) => words.squareOf(seat.square),
      );

  static List<ScoreNote> _notes(
    RoomSnapshot snapshot,
    List<SnakesSeat> seats,
    AppLocalizations words,
    String Function(SnakesSeat seat) detail,
  ) => [
    for (final seat in seats)
      for (final player in snapshot.players)
        if (player.seat == seat.seat)
          (
            player: player,
            score: player.score,
            detail: detail(seat),
            parts: [
              if (seat.moves.isNotEmpty) ...[
                (words.rollsCount(seat.moves.length), ScoreTone.plain),
                (words.snkLadders(seat.ladders), ScoreTone.plain),
                (words.snkSnakes(seat.snakes), ScoreTone.plain),
              ],
            ],
          ),
  ];

  @override
  PlayerCard card(
    GameRecord record,
    GameRecordPlayer player,
    AppLocalizations words,
  ) => snakesCard(player, words);

  @override
  CardRounds? rounds(GameRecord record, AppLocalizations words) => null;

  @override
  String? why(
    RoomSnapshot snapshot,
    GameOutcome outcome,
    AppLocalizations words,
  ) => null;

  @override
  List<RuleStep> howTo(GameRules rules, AppLocalizations words) =>
      snakesHowTo(rules as SnakesRules, words);

  @override
  String titleOf(GameRules rules, AppLocalizations words) => [
    words.gameSnakes,
    words.snakesLevel((rules as SnakesRules).level),
  ].join(' · ');

  @override
  Widget get backdrop => const SnakesTable();

  @override
  Color backdropColor(GameColors colors) => SnakesTable.colorOn(colors);

  @override
  Widget? chip(PlayTable table) => null;

  @override
  Widget players(BuildContext context, PlayTable table, List<SeatInfo> seats) =>
      PlayerStrip(seats: seats);

  @override
  double get beside => 0;

  @override
  Widget board(PlayTable table) => SnakesBoardArea(table);

  @override
  Widget left(PlayTable table) => SnakesSquare(table);

  @override
  Widget center(PlayTable table) => SnakesDie(table);
}
