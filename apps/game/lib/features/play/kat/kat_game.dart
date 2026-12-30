import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/kat/kat_bar.dart';
import 'package:game_night/features/play/kat/kat_board_area.dart';
import 'package:game_night/features/play/kat/kat_card.dart';
import 'package:game_night/features/play/kat/kat_how_to.dart';
import 'package:game_night/features/play/kat/kat_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart'
    show GameColors, PlayerStrip, RuleStep, ScoreTone, SeatInfo, TurnColor;
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Kat, or nine men's morris, on the play screen.
final class KatGame implements SettledGame {
  const KatGame();

  static const _engine = KatEngine();

  /// Moves before a draw can be offered.
  static const _movesToDraw = 10;

  static KatState stateOf(PlayTable table) => _engine.read(table.view.snapshot);

  @override
  KatEngine get engine => _engine;

  @override
  String get moveKind => 'roll';

  @override
  bool get isThrown => false;

  @override
  bool isThrow(RoomSnapshot snapshot) => isThrown;

  @override
  Duration timeFor(RoomEvent move, {bool isReplay = false}) =>
      KatFilm.of(KatEvent.fromMap(move.data)).total;

  @override
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  }) =>
      moves.moveKat(roomId, {...(move! as KatMove).toMap(), 'from': seen ?? 0});

  @override
  Future<Result<void>> settle(GameMoves moves, String roomId, Settling what) =>
      switch (what) {
        Settling.resign => moves.resignKat(roomId),
        Settling.offerDraw => moves.offerKatDraw(roomId),
        Settling.acceptDraw => moves.answerKatDraw(roomId, accept: true),
        Settling.refuseDraw => moves.answerKatDraw(roomId, accept: false),
      };

  @override
  Played<KatState> conclude(RoomSnapshot snapshot, {int? gaveUp}) =>
      _engine.conclude(_engine.read(snapshot), gaveUp: gaveUp);

  @override
  bool canOfferDraw(PlayTable table) =>
      stateOf(table).position.made >= _movesToDraw;

  @override
  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words) {
    final state = stateOf(table);
    final side = state.sideOf(player.seat);
    final left = state.position.leftOf(side);
    return (
      line: words.katLeft(left),
      progress: left / state.book.board.pieces,
      look: player.seat == state.turn
          ? SeatLook.active
          : player.forfeited
          ? SeatLook.out
          : SeatLook.waiting,
      marker: KatPiece(side),
    );
  }

  @override
  TurnColor turnColor(PlayTable table, RoomPlayer player) =>
      colorOf(stateOf(table).sideOf(player.seat));

  static TurnColor colorOf(KatSide side) =>
      side == KatSide.light ? TurnColor.white : TurnColor.black;

  @override
  int? goalOf(GameRules rules) => (rules as KatRules).pieces;

  @override
  List<ScoreNote> scores(PlayTable table, AppLocalizations words) {
    final state = stateOf(table);
    return _notes(table.view.snapshot, state, words, (seat) {
      final side = state.sideOf(seat.seat);
      final position = state.position;
      return '${words.side(side)} · ${words.katCount('${countBits(position.of(side))}', '${position.handOf(side)}')}';
    });
  }

  @override
  List<ScoreNote> results(RoomSnapshot snapshot, AppLocalizations words) {
    final state = _engine.read(snapshot);
    return _notes(
      snapshot,
      state,
      words,
      (seat) => switch (state.places?.values.toSet().length) {
        1 => words.katDraw,
        _ => state.places?[seat.seat] == 1 ? words.katWon : words.katLost,
      },
    );
  }

  static List<ScoreNote> _notes(
    RoomSnapshot snapshot,
    KatState state,
    AppLocalizations words,
    String Function(KatSeat seat) detail,
  ) => [
    for (final player in snapshot.players)
      if (state.at(player.seat) case final seat?)
        (
          player: player,
          score: state.position.leftOf(state.sideOf(seat.seat)),
          detail: detail(seat),
          parts: [
            if (seat.turns.isNotEmpty) ...[
              (words.katMoves(seat.turns.length), ScoreTone.plain),
              (words.katKats(seat.mills), ScoreTone.plain),
              (words.katTaken('${seat.taken}'), ScoreTone.plain),
            ],
          ],
        ),
  ];

  @override
  PlayerCard card(
    GameRecord record,
    GameRecordPlayer player,
    AppLocalizations words,
  ) => katCard(record, player, words);

  @override
  CardRounds? rounds(GameRecord record, AppLocalizations words) => null;

  @override
  String? why(
    RoomSnapshot snapshot,
    GameOutcome outcome,
    AppLocalizations words,
  ) {
    final data = snapshot.lastMove?.data;
    if (!KatEvent.isIn(data)) return '';
    final end = KatEvent.fromMap(data!).end;
    if (end == null) return '';
    final loser = outcome.players.where((p) => p.place > 1).firstOrNull;
    final isMe = outcome.result == OutcomeFor.loss;
    return words.sentence(words.endOf(end, loser: isMe ? null : loser?.name));
  }

  @override
  List<RuleStep> howTo(GameRules rules, AppLocalizations words) =>
      katHowTo(rules as KatRules, words);

  @override
  String titleOf(GameRules rules, AppLocalizations words) => [
    words.gameKat,
    words.morris('${(rules as KatRules).pieces}'),
  ].join(' · ');

  @override
  Widget get backdrop => const KatTable();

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
  Widget board(PlayTable table) => KatBoardArea(table);

  @override
  Widget left(PlayTable table) => KatCount(table);

  @override
  Widget center(PlayTable table) => KatHint(table);
}
