import 'package:flutter/widgets.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/play/carrom/carrom_bar.dart';
import 'package:game_night/features/play/carrom/carrom_board_area.dart';
import 'package:game_night/features/play/carrom/carrom_card.dart';
import 'package:game_night/features/play/carrom/carrom_how_to.dart';
import 'package:game_night/features/play/carrom/carrom_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Carrom on the play screen, for two or for two teams of two.
final class CarromGameScreen implements PlayGame {
  const CarromGameScreen();

  static const _engine = CarromEngine();

  /// Pieces of each colour.
  static const _pieces = 9;

  static CarromState stateOf(PlayTable table) =>
      _engine.read(table.view.snapshot);

  /// How [move] looks on the board of [game]. A computer player lines its shot
  /// up first, as everyone sees a person do, and so does everyone in a replay.
  static CarromFilm? filmOf(
    RoomEvent move,
    CarromGame game, {
    bool isReplay = false,
  }) {
    final event = CarromEvent.tryParse(move.data, game);
    return event == null
        ? null
        : CarromFilm(
            event,
            side: game.sideOf(move.seat ?? 0),
            hasLead: isReplay || LocalTable.isBot(move.userId ?? ''),
          );
  }

  @override
  CarromEngine get engine => _engine;

  @override
  String get moveKind => 'roll';

  @override
  bool get isThrown => false;

  @override
  bool isThrow(RoomSnapshot snapshot) => isThrown;

  @override
  Duration timeFor(RoomEvent move, {bool isReplay = false}) =>
      filmOf(
        move,
        CarromGame.start(const [0, 1], target: 0),
        isReplay: isReplay,
      )?.total ??
      Duration.zero;

  @override
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  }) => moves.shootCarrom(roomId, (move! as CarromStroke).toShotMap());

  @override
  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words) {
    final CarromState(:game, :turn) = stateOf(table);
    final team = game.teamOf(player.seat);
    final color = game.colorOf(team);
    final points = game.pointsOf(team);
    return (
      line: game.target > 0 ? '$points' : words.leftOf(game, team),
      progress: game.target > 0
          ? points / game.target
          : 1 - game.leftOf(color) / _pieces,
      look: player.seat == turn
          ? SeatLook.active
          : player.forfeited
          ? SeatLook.out
          : SeatLook.waiting,
      marker: CarromDisc(color),
    );
  }

  @override
  TurnColor turnColor(PlayTable table, RoomPlayer player) {
    final game = stateOf(table).game;
    return game.colorOf(game.teamOf(player.seat)) == CarromColor.white
        ? TurnColor.white
        : TurnColor.black;
  }

  @override
  int? goalOf(GameRules rules) => switch ((rules as CarromRules).target) {
    0 => _pieces,
    final target => target,
  };

  @override
  List<ScoreNote> scores(PlayTable table, AppLocalizations words) {
    final state = stateOf(table);
    final game = state.game;
    return _notes(
      table.view.snapshot,
      state,
      score: (team) => game.target > 0
          ? game.pointsOf(team)
          : _pieces - game.leftOf(game.colorOf(team)),
      detail: (team) =>
          '${words.colorOf(game.colorOf(team))} · ${words.leftOf(game, team)}',
      words: words,
    );
  }

  @override
  List<ScoreNote> results(RoomSnapshot snapshot, AppLocalizations words) {
    final state = _engine.read(snapshot);
    final game = state.game;
    return _notes(
      snapshot,
      state,
      score: game.pointsOf,
      detail: (team) => words.crmStatBoards(
        game.won.where((board) => board.team == team).length,
      ),
      words: words,
    );
  }

  static List<ScoreNote> _notes(
    RoomSnapshot snapshot,
    CarromState state, {
    required int Function(int team) score,
    required String Function(int team) detail,
    required AppLocalizations words,
  }) => [
    for (final player in snapshot.players)
      if (state.seats.where((one) => one.seat == player.seat).firstOrNull
          case final seat?)
        (
          player: player,
          score: score(state.game.teamOf(seat.seat)),
          detail: detail(state.game.teamOf(seat.seat)),
          parts: _parts(seat, words),
        ),
  ];

  static List<(String, ScoreTone)> _parts(
    CarromSeat seat,
    AppLocalizations words,
  ) {
    final shots = seat.turns.where((turn) => !turn.isPass).toList();
    int count(CarromColor color) => shots
        .expand((turn) => turn.pocketed)
        .where((one) => one == color)
        .length;
    final fouls = shots
        .where((turn) => turn.foul != null || turn.illegal != null)
        .length;
    if (shots.isEmpty) return const [];
    return [
      (words.crmStatShots(shots.length), ScoreTone.plain),
      (words.crmStatWhite('${count(CarromColor.white)}'), ScoreTone.plain),
      (words.crmStatBlack('${count(CarromColor.black)}'), ScoreTone.plain),
      if (shots.any((turn) => turn.queen == CarromQueen.cover))
        (words.crmQueen, ScoreTone.plain),
      if (fouls > 0) (words.crmStatFouls(fouls), ScoreTone.plain),
    ];
  }

  @override
  PlayerCard card(
    GameRecord record,
    GameRecordPlayer player,
    AppLocalizations words,
  ) => carromCard(player, words);

  @override
  CardRounds? rounds(GameRecord record, AppLocalizations words) => null;

  @override
  String? why(
    RoomSnapshot snapshot,
    GameOutcome outcome,
    AppLocalizations words,
  ) {
    final game = _engine.read(snapshot).game;
    if (game.target > 0) return null;
    final board = game.won.firstOrNull;
    return board == null
        ? ''
        : words.sentence(words.crmResultWin('${board.points}'));
  }

  @override
  List<RuleStep> howTo(GameRules rules, AppLocalizations words) =>
      carromHowTo(rules as CarromRules, words);

  @override
  String titleOf(GameRules rules, AppLocalizations words) => [
    words.gameCarrom,
    if ((rules as CarromRules).players == 4)
      words.crmDoubles
    else
      words.crmSingles,
  ].join(' ');

  @override
  Widget get backdrop => const CarromTable();

  @override
  Color backdropColor(GameColors colors) => CarromTable.gapOn(colors);

  @override
  Widget? chip(PlayTable table) => CarromQueenChip(table);

  @override
  Widget players(BuildContext context, PlayTable table, List<SeatInfo> seats) =>
      PlayerStrip(seats: seats);

  @override
  double get beside => carromBeside;

  @override
  Widget board(PlayTable table) => CarromBoardArea(table);

  @override
  Widget left(PlayTable table) => CarromLeft(table);

  @override
  Widget center(PlayTable table) => CarromCenter(table);
}
