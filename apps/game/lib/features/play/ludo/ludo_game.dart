import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/ludo/ludo_bar.dart';
import 'package:game_night/features/play/ludo/ludo_board_area.dart';
import 'package:game_night/features/play/ludo/ludo_card.dart';
import 'package:game_night/features/play/ludo/ludo_how_to.dart';
import 'package:game_night/features/play/ludo/ludo_layout.dart';
import 'package:game_night/features/play/ludo/ludo_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart' hide SeatState;
import 'package:gn_game_render/gn_game_render.dart';

/// Ludo on the play screen.
final class LudoGame implements PlayGame {
  const LudoGame();

  static const _engine = LudoEngine();

  static LudoState stateOf(PlayTable table) =>
      _engine.read(table.view.snapshot);

  @override
  LudoEngine get engine => _engine;

  @override
  String get moveKind => 'roll';

  @override
  bool get isThrown => false;

  /// First the die, and then a piece.
  @override
  bool isThrow(RoomSnapshot snapshot) => _engine.read(snapshot).die == null;

  @override
  Duration timeFor(RoomEvent move, {bool isReplay = false}) =>
      LudoFilm(LudoEvent.fromMap(move.data)).total;

  @override
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  }) => switch (move) {
    LudoPick(:final piece) => moves.moveLudo(roomId, piece, seen: seen),
    _ => moves.rollLudo(roomId, seen: seen),
  };

  @override
  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words) {
    final state = stateOf(table);
    final seat = state.at(player.seat);
    return (
      line: '${seat?.home ?? 0}/${seat?.pieces.length ?? 0}',
      progress: seat?.progress ?? 0,
      look: player.seat == state.turn
          ? SeatLook.active
          : player.forfeited
          ? SeatLook.out
          : SeatLook.waiting,
      marker: seat == null ? null : LudoPiece(seat.corner),
    );
  }

  @override
  TurnColor turnColor(PlayTable table, RoomPlayer player) => TurnColor(
    LudoColors.corners[stateOf(table).at(player.seat)?.corner ?? 0],
  );

  @override
  int? goalOf(GameRules rules) {
    final LudoRules(:pieces, :teams) = rules as LudoRules;
    return teams ? 2 * pieces : pieces;
  }

  @override
  List<ScoreNote> scores(PlayTable table, AppLocalizations words) =>
      _notes(table.view.snapshot, words);

  @override
  List<ScoreNote> results(RoomSnapshot snapshot, AppLocalizations words) =>
      _notes(snapshot, words);

  /// The race as it stands, the furthest first.
  static List<ScoreNote> _notes(RoomSnapshot snapshot, AppLocalizations words) {
    final state = _engine.read(snapshot);
    final order = [...state.seats]
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        return byScore != 0 ? byScore : b.steps.compareTo(a.steps);
      });
    return [
      for (final seat in order)
        for (final player in snapshot.players)
          if (player.seat == seat.seat)
            (
              player: player,
              score: player.score,
              detail: words.homeOf(seat.home, seat.pieces.length),
              parts: [
                (words.rollsCount(seat.tally.rolls), ScoreTone.plain),
                (words.ludoCaptures('${seat.tally.captures}'), ScoreTone.plain),
                (words.ludoLost('${seat.tally.lost}'), ScoreTone.plain),
              ],
            ),
    ];
  }

  @override
  PlayerCard card(
    GameRecord record,
    GameRecordPlayer player,
    AppLocalizations words,
  ) => ludoCard(player, words);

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
      ludoHowTo(rules as LudoRules, words);

  @override
  String titleOf(GameRules rules, AppLocalizations words) {
    final LudoRules(:teams, :pieces) = rules as LudoRules;
    return [
      words.gameLudo,
      teams ? words.sumLudoTeams : words.sumLudoSolo,
      if (pieces == RuleChoices.ludoPieces.last) words.ludoQuick,
    ].join(' · ');
  }

  @override
  Widget get backdrop => const LudoTable();

  @override
  Color backdropColor(GameColors colors) => LudoTable.colorOn(colors);

  @override
  Widget? chip(PlayTable table) => null;

  /// The two teams, when the players themselves sit at their corners.
  @override
  Widget? players(BuildContext context, PlayTable table, List<SeatInfo> seats) {
    final state = stateOf(table);
    return switch (LudoLayout.of(context, hasTeams: state.rules.teams).row) {
      LudoRow.everyone => PlayerStrip(seats: seats),
      LudoRow.none => null,
      LudoRow.teams => PlayerStrip(
        seats: _teams(table, state, seats, AppLocalizations.of(context)),
      ),
    };
  }

  static List<SeatInfo> _teams(
    PlayTable table,
    LudoState state,
    List<SeatInfo> seats,
    AppLocalizations words,
  ) => [
    for (final side in {for (final one in state.seats) state.sideOf(one)})
      _team(
        table,
        [
          for (final one in state.seats)
            if (state.sideOf(one) == side) one,
        ],
        seats,
        words,
      ),
  ];

  /// Two partners on one card. [seats] are of everyone, in the order of the
  /// players.
  static SeatInfo _team(
    PlayTable table,
    List<LudoSeat> team,
    List<SeatInfo> seats,
    AppLocalizations words,
  ) {
    final players = table.view.snapshot.players;
    final both = [
      for (final (at, player) in players.indexed)
        if (team.any((one) => one.seat == player.seat)) seats[at],
    ];
    final isMine = both.any((info) => info.me);
    final isActive = both.any((info) => info.state == SeatState.active);
    final home = team.fold(0, (sum, one) => sum + one.home);
    final pieces = team.fold(0, (sum, one) => sum + one.pieces.length);
    SeatInfo face(SeatInfo info, {SeatInfo? partner}) => SeatInfo(
      name: isMine
          ? words.ludoYourTeam
          : both.map((one) => firstNameOf(one.name)).join(', '),
      initialOf: info.initialOf,
      color: info.color,
      image: info.image,
      isTalking: info.isTalking,
      gap: info.gap,
      turn:
          (both.where((one) => one.state == SeatState.active).firstOrNull ??
                  info)
              .turn,
      me: isMine,
      line: words.ludoHomeShort('$pieces', '$home'),
      state: isActive && partner != null ? SeatState.active : SeatState.waiting,
      partner: partner,
    );
    return face(both.first, partner: face(both.last));
  }

  @override
  double get beside => 0;

  @override
  Widget board(PlayTable table) => LudoBoardArea(table);

  @override
  Widget left(PlayTable table) => LudoHome(table);

  @override
  Widget center(PlayTable table) => LudoDieButton(table);
}
