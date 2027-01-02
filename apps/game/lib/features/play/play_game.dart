import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/archery/archery_game.dart';
import 'package:game_night/features/play/bluff/bluff_game.dart';
import 'package:game_night/features/play/call_break/call_break_game.dart';
import 'package:game_night/features/play/carrom/carrom_game.dart';
import 'package:game_night/features/play/double_six/double_six_game.dart';
import 'package:game_night/features/play/kat/kat_game.dart';
import 'package:game_night/features/play/ludo/ludo_game.dart';
import 'package:game_night/features/play/play_view.dart';
import 'package:game_night/features/play/rung/rung_game.dart';
import 'package:game_night/features/play/snakes/snakes_game.dart';
import 'package:game_night/features/play/tic_tac_toe/tic_tac_toe_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What a game brings to the play screen. The rest of the screen is the same
/// for all of them.
///
/// To add a game: implement this in its own folder and add it to [playGames].
abstract interface class PlayGame {
  /// Its rules, for a game this phone is the referee of.
  GameEngine<GameState, Object?> get engine;

  /// The kind of room event a move is.
  String get moveKind;

  /// Every move is a throw of the dice, so nobody plays better than others.
  bool get isThrown;

  /// The next move in [snapshot] is a throw. The dice are in the air as soon
  /// as it is asked for.
  bool isThrow(RoomSnapshot snapshot);

  /// How long the board takes to show [move]. A replay may show more of it.
  Duration timeFor(RoomEvent move, {bool isReplay});

  /// Asks the server for a move. A dice game needs no [move]: the server
  /// throws.
  Future<Result<Map<String, Object?>>> send(
    GameMoves moves,
    String roomId, {
    int? seen,
    Object? move,
  });

  SeatNote seat(PlayTable table, RoomPlayer player, AppLocalizations words);

  /// The colour of [player]'s pieces, which everything that says whose turn it
  /// is has while they play.
  TurnColor turnColor(PlayTable table, RoomPlayer player);

  /// The score that ends it. Null when the best score wins.
  int? goalOf(GameRules rules);

  /// How everyone stands, best told from what they made it from.
  List<ScoreNote> scores(PlayTable table, AppLocalizations words);

  /// How everyone played, once it is over.
  List<ScoreNote> results(RoomSnapshot snapshot, AppLocalizations words);

  /// How [player] played a saved game, for its scorecard.
  PlayerCard card(
    GameRecord record,
    GameRecordPlayer player,
    AppLocalizations words,
  );

  /// What everyone made of each round, side by side. Null for a game that
  /// isn't played in rounds.
  CardRounds? rounds(GameRecord record, AppLocalizations words);

  /// How it was won, when there is more to it than the score.
  String? why(
    RoomSnapshot snapshot,
    GameOutcome outcome,
    AppLocalizations words,
  );

  /// How [rules] are played, in the order a player needs to know.
  List<RuleStep> howTo(GameRules rules, AppLocalizations words);

  /// What is played, under the room's name.
  String titleOf(GameRules rules, AppLocalizations words);

  /// What the whole screen lies on, and its colour on [colors]' board.
  Widget get backdrop;
  Color backdropColor(GameColors colors);

  /// Something about the game that has to be in sight, at the top.
  Widget? chip(PlayTable table);

  /// Fills what is left of the screen.
  Widget board(PlayTable table);

  /// The row of players over the board. Null when they all sit round it.
  Widget? players(BuildContext context, PlayTable table, List<SeatInfo> seats);

  /// How wide what stands at each side of the board is. A game that has
  /// something there can be played with the phone on its side.
  double get beside;

  /// The bottom bar: what the player has, and the one thing to do.
  Widget? left(PlayTable table);
  Widget? center(PlayTable table);
}

/// A game the players can end themselves, by giving up or agreeing to a draw.
abstract interface class SettledGame implements PlayGame {
  Future<Result<void>> settle(GameMoves moves, String roomId, Settling what);

  /// The same on this phone: the player in seat [gaveUp] does, or without one
  /// it is a draw.
  Played<GameState> conclude(RoomSnapshot snapshot, {int? gaveUp});

  /// Whether it has gone on for long enough to offer a draw.
  bool canOfferDraw(PlayTable table);
}

/// A game in which someone may go before it is their turn.
abstract interface class CutInGame implements PlayGame {
  /// Whether whoever sits in [seat] may, now.
  bool mayCutIn(RoomSnapshot snapshot, int seat);
}

enum Settling { resign, offerDraw, acceptDraw, refuseDraw }

const playGames = <GameKind, PlayGame>{
  GameKind.doubleSix: DoubleSixGame(),
  GameKind.snakes: SnakesGame(),
  GameKind.kat: KatGame(),
  GameKind.carrom: CarromGameScreen(),
  GameKind.ludo: LudoGame(),
  GameKind.ticTacToe: TicTacToeGame(),
  GameKind.rung: RungGame(),
  GameKind.callBreak: CallBreakGame(),
  GameKind.bluff: BluffGame(),
  GameKind.archery: ArcheryGame(),
};

/// What a player's card says. The [marker] is what they play with, such as
/// their pawn.
typedef SeatNote = ({
  String line,
  double progress,
  SeatLook look,
  Widget? marker,
});

enum SeatLook { waiting, active, done, out }

/// A player in the list of scores.
typedef ScoreNote = ({
  RoomPlayer player,

  /// What counts in this game.
  int score,
  String detail,
  List<(String, ScoreTone)> parts,
});

/// A player's part of a scorecard: numbers with what they count, then every
/// move under a [title].
typedef PlayerCard = ({
  String title,
  List<(String value, String label)> stats,
  List<CardLine> lines,
});

/// A cell for each player of the record in each of the [rows], and what a cell
/// that stands out means.
typedef CardRounds = ({
  String title,
  String corner,
  String goodMeans,
  String badMeans,
  List<(String name, List<(String, CardTone)> cells)> rows,
});

/// A game with everything its board needs to show it and play on it, whoever
/// the referee is.
@immutable
final class PlayTable {
  const PlayTable({
    required this.view,
    required this.userId,
    required this.clock,
    required this.onPlay,
    this.isShared = false,
    this.isReplay = false,
    this.onReroll,
    this.reroll,
    this.onSettle,
    this.onCutIn,
    this.aim = noAim,
    this.onAim,
  });

  /// A game without a limit on the time.
  static final noClock = ValueNotifier<Countdown?>(null);

  /// Nobody else aims.
  static const noAim = AlwaysStoppedAnimation<Map<String, Object?>?>(null);

  final PlayView view;

  /// Who holds this phone.
  final String userId;

  /// The phone goes round, so everyone is called by name.
  final bool isShared;

  /// It was played before, so nobody plays now.
  final bool isReplay;

  /// What is left of the turn. Null without a limit.
  final ValueListenable<Countdown?> clock;

  /// Turns have a limit, also while no time runs.
  bool get isTimed => !identical(clock, noClock) && view.room.rules.timer > 0;

  /// Plays a move of the player on turn.
  final void Function([Object? move]) onPlay;

  /// Throws the last roll away and rolls again.
  final VoidCallback? onReroll;

  /// What that costs. Null when it can't be done now.
  final RerollPrice? reroll;

  /// Ends the game without a last move. Null where that can't be done.
  final void Function(Settling what)? onSettle;

  /// Plays a move of this player while someone else is on turn, in a
  /// [CutInGame]. Null where that can't be done.
  final void Function(Object move)? onCutIn;

  /// How the player on turn lines up a shot on their own phone, a few times a
  /// second.
  final ValueListenable<Map<String, Object?>?> aim;

  /// Tells the other phones the same. Null when there are none.
  final void Function(Map<String, Object?> aim)? onAim;

  /// This phone is the referee.
  bool get isLocal => view.room.code.isEmpty;

  /// Who offers a draw and waits for an answer.
  RoomPlayer? get drawOfferedBy => view.snapshot.players
      .where((player) => player.seat == view.room.state['draw'])
      .firstOrNull;

  bool get isMyTurn => !isReplay && view.isTurnOf(userId);
  bool get canPlay => !isReplay && view.canPlay(userId);
  RoomPlayer? get onTurn => view.snapshot.turnPlayer;

  /// Whose dice lie on the table and whose colours it wears: of who made the
  /// move that is shown, and from the moment that is done of who is on turn.
  /// Once the game is over it is who played last.
  RoomPlayer? get playing {
    final last = view.last;
    if (last == null || (!view.isShowing && onTurn != null)) return onTurn;
    return view.snapshot.players
            .where((player) => player.userId == last.userId)
            .firstOrNull ??
        onTurn;
  }

  /// The words can say "you".
  bool get isYou => !isShared && view.isTurnOf(userId);
  bool isMe(RoomPlayer player) => !isShared && player.userId == userId;
}

/// A ticket the player has, or gems.
typedef RerollPrice = ({int amount, bool isTicket});
