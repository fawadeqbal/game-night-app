import 'package:flutter/widgets.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/play/archery/archery_bar.dart';
import 'package:game_night/features/play/archery/archery_board_area.dart';
import 'package:game_night/features/play/archery/archery_card.dart';
import 'package:game_night/features/play/archery/archery_how_to.dart';
import 'package:game_night/features/play/archery/archery_show.dart';
import 'package:game_night/features/play/archery/archery_stage.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Archery on the play screen. The range fills all of it, and everything else
/// stands on top.
final class ArcheryGame implements PlayGame {
  const ArcheryGame();

  static const _engine = ArcheryEngine();

  static ArcheryState stateOf(PlayTable table) =>
      _engine.read(table.view.snapshot);

  @override
  ArcheryEngine get engine => _engine;

  @override
  String get moveKind => 'roll';

  @override
  bool get isThrown => false;

  @override
  bool isThrow(RoomSnapshot snapshot) => isThrown;

  @override
  Duration timeFor(RoomEvent move, {bool isReplay = false}) =>
      !ArcheryEvent.isIn(move.data)
      ? Duration.zero
      : ArcheryShow(
          event: ArcheryEvent.fromMap(move.data),
          seat: move.seat ?? 0,
          before: null,
          hasLead: isReplay || LocalTable.isBot(move.userId ?? ''),
        ).total;

  @override
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  }) => moves.shootArrow(
    roomId,
    ArcheryEvent.writeShot((move! as ArcheryMove).shot!),
    seen: seen,
  );

  /// Everyone shoots this many arrows.
  static int _arrowsIn(GameRules rules) =>
      (rules as ArcheryRules).rounds * ArcheryState.arrowsInRound;

  @override
  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words) {
    final state = stateOf(table);
    final arrows = state.at(player.seat)?.arrows ?? const [];
    return (
      line: '${player.score}',
      progress: arrows.length / _arrowsIn(state.rules),
      look: player.seat == state.turn
          ? SeatLook.active
          : player.forfeited
          ? SeatLook.out
          : SeatLook.waiting,
      marker: ArrowVanes(player.seat),
    );
  }

  @override
  TurnColor turnColor(PlayTable table, RoomPlayer player) =>
      TurnColor(ArcheryColors.vanes[player.seat % ArcheryColors.vanes.length]);

  @override
  int? goalOf(GameRules rules) => null;

  @override
  List<ScoreNote> scores(PlayTable table, AppLocalizations words) =>
      _notes(table.view.snapshot, words);

  @override
  List<ScoreNote> results(RoomSnapshot snapshot, AppLocalizations words) =>
      _notes(snapshot, words);

  static List<ScoreNote> _notes(RoomSnapshot snapshot, AppLocalizations words) {
    final state = _engine.read(snapshot);
    return [
      for (final player in snapshot.players)
        if (state.at(player.seat) case final seat?)
          (
            player: player,
            score: seat.score,
            detail: words.arcStatTens(
              seat.arrows
                  .where((one) => one.points == 10 && !one.isDecider)
                  .length,
            ),
            parts: [
              for (final arrow in seat.arrows)
                if (!arrow.isDecider)
                  (
                    '${arrow.points}',
                    arrow.points >= 9 ? ScoreTone.gold : ScoreTone.plain,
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
  ) => archeryCard(player, words);

  @override
  CardRounds? rounds(GameRecord record, AppLocalizations words) =>
      archeryRounds(record, words);

  @override
  String? why(
    RoomSnapshot snapshot,
    GameOutcome outcome,
    AppLocalizations words,
  ) {
    final hadDecider = _engine
        .read(snapshot)
        .seats
        .any((seat) => seat.arrows.any((one) => one.isDecider));
    return hadDecider && !outcome.isTie ? words.arcWhyDecider : null;
  }

  @override
  List<RuleStep> howTo(GameRules rules, AppLocalizations words) =>
      archeryHowTo(rules as ArcheryRules, words);

  @override
  String titleOf(GameRules rules, AppLocalizations words) => [
    words.gameArchery,
    (rules as ArcheryRules).isFar ? words.sumArcLong : words.sumArcShort,
  ].join(' · ');

  @override
  Widget get backdrop => const ArcheryBackdrop();

  @override
  Color backdropColor(GameColors colors) => ArcheryColors.veil;

  @override
  Widget? chip(PlayTable table) => ArcheryRoundChip(table);

  @override
  Widget players(BuildContext context, PlayTable table, List<SeatInfo> seats) =>
      PlayerStrip(seats: seats);

  @override
  double get beside => 0;

  @override
  Widget board(PlayTable table) => ArcheryBoardArea(table);

  @override
  Widget left(PlayTable table) => ArcheryPoints(table);

  @override
  Widget center(PlayTable table) => ArcheryHint(table);
}
