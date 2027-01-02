import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';

/// What a host can choose from, and what a new room starts with.
abstract final class RuleChoices {
  /// A little easier than the server's own defaults, which old rooms rely on.
  static GameRules startOf(GameKind game) => switch (game) {
    GameKind.doubleSix => const GameRules.doubleSix(rerolls: 1),
    GameKind.snakes => const GameRules.snakes(level: SnakesLevel.medium),
    GameKind.kat => const GameRules.kat(),
    GameKind.carrom => const GameRules.carrom(),
    GameKind.ludo => const GameRules.ludo(),
    GameKind.ticTacToe => const GameRules.ticTacToe(),
    GameKind.rung => const GameRules.rung(),
    GameKind.callBreak => const GameRules.callBreak(),
    GameKind.bluff => const GameRules.bluff(),
    GameKind.archery => const GameRules.archery(),
  };

  /// Seconds for a turn. 0 is no timer.
  static List<int> timersOf(GameKind game) => switch (game) {
    GameKind.doubleSix ||
    GameKind.snakes ||
    GameKind.ludo ||
    GameKind.ticTacToe => const [0, 10, 15, 20, 30],
    GameKind.kat => const [0, 20, 30, 45, 60],
    GameKind.carrom ||
    GameKind.rung ||
    GameKind.callBreak ||
    GameKind.bluff ||
    GameKind.archery => const [0, 15, 20, 30],
  };

  /// Whether there is anything to choose without the server, where nothing
  /// has a timer.
  static bool hasOffline(GameKind game) =>
      game != GameKind.ticTacToe && game != GameKind.bluff;

  static const dice = [1, 2];
  static const leastResults = 1;
  static const mostResults = 50;
  static const results = [1, 3, 5, 6, 10];
  static const rerolls = [0, 1, 3];

  static const katPieces = [9, 12, 6, 3];
  static const katQuietLimits = [0, 30, 50, 100];

  static const ludoPieces = [4, 2];

  static const carromPlayers = [2, 4];
  static const carromTargets = [0, 12, 25];

  static const rungTargets = [0, 5, 10];
  static const callBreakHands = [1, 3, 5];
  static const archeryRounds = [3, 6];

  /// The most boards a game to [target] points lasts.
  static int carromBoards(int target) => switch (target) {
    25 => 8,
    12 => 4,
    _ => 1,
  };

  /// What a re-roll costs without a token.
  static const rerollGems = 5;
}

/// Changing the size of a Kat board sets what goes with it: three pieces have
/// no taking or flying, and six don't fly unless the host says so.
extension KatSizes on KatRules {
  bool get isSmallest => pieces == 3;

  KatRules withPieces(int pieces) => pieces == 3
      ? KatRules(
          pieces: pieces,
          fly: false,
          quietLimit: quietLimit,
          timer: timer,
        )
      : copyWith(pieces: pieces, fly: pieces != 6);
}

/// Without a server nobody has to be hurried and nothing can be bought.
extension OfflineRules on GameRules {
  GameRules get offline => withTimer(0).withoutCoins;

  /// For a game that can't take or give anything: nothing in it costs gems.
  GameRules get withoutCoins => switch (this) {
    final DoubleSixRules rules => rules.copyWith(rerolls: 0),
    final rules => rules,
  };
}

/// Every game has a timer, whatever else it has.
extension TimerRules on GameRules {
  GameRules withTimer(int seconds) => switch (this) {
    final DoubleSixRules rules => rules.copyWith(timer: seconds),
    final SnakesRules rules => rules.copyWith(timer: seconds),
    final KatRules rules => rules.copyWith(timer: seconds),
    final CarromRules rules => rules.copyWith(timer: seconds),
    final LudoRules rules => rules.copyWith(timer: seconds),
    final TicTacToeRules rules => rules.copyWith(timer: seconds),
    final RungRules rules => rules.copyWith(timer: seconds),
    final CallBreakRules rules => rules.copyWith(timer: seconds),
    final BluffRules rules => rules.copyWith(timer: seconds),
    final ArcheryRules rules => rules.copyWith(timer: seconds),
  };
}
