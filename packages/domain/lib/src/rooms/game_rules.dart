import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_domain/src/game_kind.dart';

part 'game_rules.freezed.dart';

/// How pieces in a row of three are protected in Kat.
enum KatTake { protect, always, strict }

/// The board a game of Snakes is played on.
enum SnakesLevel { easy, medium, hard }

/// What the host chose for a game. One type per game, with the defaults the
/// server uses. [toMap] and [GameRules.fromMap] are the stored form, shared by
/// the server, the web app and games saved on the phone.
@freezed
sealed class GameRules with _$GameRules {
  const factory GameRules.doubleSix({
    @Default(2) int dice,

    /// Results each player needs, 1 to 50.
    @Default(5) int results,
    @Default(15) int timer,

    /// Gem re-rolls each player may buy: 0, 1 or 3.
    @Default(0) int rerolls,
  }) = DoubleSixRules;

  const factory GameRules.snakes({
    /// An exact roll is needed to land on 100.
    @Default(true) bool exact,

    /// A six gives another roll.
    @Default(true) bool sixRollsAgain,
    @Default(SnakesLevel.hard) SnakesLevel level,
    @Default(15) int timer,
  }) = SnakesRules;

  const factory GameRules.kat({
    /// Pieces each: 3, 6, 9 or 12.
    @Default(9) int pieces,

    /// A player down to three pieces may move anywhere.
    @Default(true) bool fly,
    @Default(KatTake.protect) KatTake take,

    /// Two rows at once take two pieces.
    @Default(false) bool doubleTake,

    /// Moves without a capture before it's a draw. 0 is never.
    @Default(50) int quietLimit,
    @Default(30) int timer,
  }) = KatRules;

  const factory GameRules.carrom({
    /// 2 for singles, 4 for two teams of two.
    @Default(2) int players,

    /// Points to win the game. 0 plays one board.
    @Default(0) int target,
    @Default(20) int timer,
  }) = CarromRules;

  const factory GameRules.ludo({
    /// 4 players in two teams, partners across from each other.
    @Default(false) bool teams,

    /// Pieces each: 4, or 2 for a quick game.
    @Default(4) int pieces,
    @Default(15) int timer,
  }) = LudoRules;

  const factory GameRules.ticTacToe({@Default(15) int timer}) = TicTacToeRules;

  const factory GameRules.rung({
    /// Double sir: only two tricks in a row are taken. Otherwise every trick
    /// counts at once, which is single sir.
    @Default(false) bool isDouble,

    /// Points to win the game. 0 plays one hand.
    @Default(0) int target,
    @Default(20) int timer,
  }) = RungRules;

  const factory GameRules.callBreak({
    /// How many hands a game has.
    @Default(5) int hands,
    @Default(20) int timer,
  }) = CallBreakRules;

  const factory GameRules.bluff({@Default(20) int timer}) = BluffRules;

  const factory GameRules.archery({
    /// From 40 to 90 metres at the large face. Otherwise from 10 to 35 at the
    /// small one.
    @Default(false) bool isFar,

    /// How often the target moves back: 3 or 6 rounds of three arrows.
    @Default(3) int rounds,
    @Default(20) int timer,
  }) = ArcheryRules;

  const GameRules._();

  /// The server's defaults for [game].
  factory GameRules.of(GameKind game) => switch (game) {
    GameKind.doubleSix => const GameRules.doubleSix(),
    GameKind.snakes => const GameRules.snakes(),
    GameKind.kat => const GameRules.kat(),
    GameKind.carrom => const GameRules.carrom(),
    GameKind.ludo => const GameRules.ludo(),
    GameKind.ticTacToe => const GameRules.ticTacToe(),
    GameKind.rung => const GameRules.rung(),
    GameKind.callBreak => const GameRules.callBreak(),
    GameKind.bluff => const GameRules.bluff(),
    GameKind.archery => const GameRules.archery(),
  };

  /// Reads the stored form. A missing or unknown value takes the default, so
  /// old saved games and newer servers both open.
  factory GameRules.fromMap(GameKind game, Map<String, Object?> map) {
    int number(String key, int fallback) =>
        (map[key] as num?)?.toInt() ?? fallback;
    bool flag(String key, {required bool fallback}) =>
        map[key] as bool? ?? fallback;
    return switch (game) {
      GameKind.doubleSix => GameRules.doubleSix(
        dice: number('dice', 2),
        results: number('results', 5),
        timer: number('timer', 15),
        rerolls: number('reroll', 0),
      ),
      GameKind.snakes => GameRules.snakes(
        exact: flag('exact', fallback: true),
        sixRollsAgain: flag('six', fallback: true),
        level: SnakesLevel.values.asNameMap()[map['level']] ?? SnakesLevel.hard,
        timer: number('timer', 15),
      ),
      GameKind.kat => GameRules.kat(
        pieces: number('v', 9),
        fly: flag('fly', fallback: true),
        take: KatTake.values.asNameMap()[map['take']] ?? KatTake.protect,
        doubleTake: number('dbl', 1) == 2,
        quietLimit: number('quiet', 50),
        timer: number('timer', 30),
      ),
      GameKind.carrom => GameRules.carrom(
        players: number('players', 2),
        target: number('to', 0),
        timer: number('timer', 20),
      ),
      GameKind.ludo => GameRules.ludo(
        teams: flag('teams', fallback: false),
        pieces: number('pieces', 4) == 2 ? 2 : 4,
        timer: number('timer', 15),
      ),
      GameKind.ticTacToe => GameRules.ticTacToe(timer: number('timer', 15)),
      GameKind.rung => GameRules.rung(
        isDouble: number('sir', 1) == 2,
        target: number('to', 0),
        timer: number('timer', 20),
      ),
      GameKind.callBreak => GameRules.callBreak(
        hands: number('hands', 5),
        timer: number('timer', 20),
      ),
      GameKind.bluff => GameRules.bluff(timer: number('timer', 20)),
      GameKind.archery => GameRules.archery(
        isFar: map['range'] == 'long',
        rounds: number('rounds', 3) == 6 ? 6 : 3,
        timer: number('timer', 20),
      ),
    };
  }

  /// Seconds for a turn. 0 is no timer.
  @override
  int get timer;

  GameKind get game => switch (this) {
    DoubleSixRules() => GameKind.doubleSix,
    SnakesRules() => GameKind.snakes,
    KatRules() => GameKind.kat,
    CarromRules() => GameKind.carrom,
    LudoRules() => GameKind.ludo,
    TicTacToeRules() => GameKind.ticTacToe,
    RungRules() => GameKind.rung,
    CallBreakRules() => GameKind.callBreak,
    BluffRules() => GameKind.bluff,
    ArcheryRules() => GameKind.archery,
  };

  Map<String, Object?> toMap() => switch (this) {
    DoubleSixRules(:final dice, :final results, :final rerolls) => {
      'dice': dice,
      'results': results,
      'timer': timer,
      if (rerolls > 0) 'reroll': rerolls,
    },
    SnakesRules(:final exact, :final sixRollsAgain, :final level) => {
      'exact': exact,
      'six': sixRollsAgain,
      'level': level.name,
      'timer': timer,
    },
    KatRules(
      :final pieces,
      :final fly,
      :final take,
      :final doubleTake,
      :final quietLimit,
    ) =>
      {
        'v': pieces,
        'fly': fly,
        'take': take.name,
        'dbl': doubleTake ? 2 : 1,
        'quiet': quietLimit,
        'timer': timer,
      },
    CarromRules(:final players, :final target) => {
      'players': players,
      'to': target,
      'timer': timer,
    },
    LudoRules(:final teams, :final pieces) => {
      'teams': teams,
      'pieces': pieces,
      'timer': timer,
    },
    TicTacToeRules() || BluffRules() => {'timer': timer},
    RungRules(:final isDouble, :final target) => {
      'sir': isDouble ? 2 : 1,
      'to': target,
      'timer': timer,
    },
    CallBreakRules(:final hands) => {'hands': hands, 'timer': timer},
    ArcheryRules(:final isFar, :final rounds) => {
      'range': isFar ? 'long' : 'short',
      'rounds': rounds,
      'timer': timer,
    },
  };

  /// Partners sit opposite in 4-player Carrom, in Ludo for teams and in Rung.
  bool get hasTeams => switch (this) {
    CarromRules(:final players) => players == 4,
    LudoRules(:final teams) => teams,
    RungRules() => true,
    _ => false,
  };
}
