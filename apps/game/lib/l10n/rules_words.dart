import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';

extension RulesWords on AppLocalizations {
  /// What a host chose, in one line.
  String rulesLine(GameRules rules) => switch (rules) {
    DoubleSixRules(:final dice, :final results, :final rerolls, :final timer) =>
      [
        diceCounted(dice, '$dice'),
        sumRolls(results),
        if (timer > 0) sumTimer('$timer'),
        if (rerolls > 0) sumRerolls(rerolls),
      ],
    SnakesRules(
      :final level,
      :final exact,
      :final sixRollsAgain,
      :final timer,
    ) =>
      [
        sumBoard(snakesLevel(level)),
        exact ? sumExact : sumAny,
        sixRollsAgain ? sumSixAgain : sumSixPlain,
        if (timer > 0) sumTurns('$timer'),
      ],
    CarromRules(:final players, :final target, :final timer) => [
      players == 4 ? sumDoubles : sumSingles,
      target == 0 ? sumOneBoard : sumTo('$target'),
      if (timer > 0) sumShots('$timer'),
    ],
    LudoRules(:final teams, :final pieces, :final timer) => [
      teams ? sumLudoTeams : sumLudoSolo,
      if (pieces == 2) sumLudoQuick,
      if (timer > 0) sumTurns('$timer'),
    ],
    TicTacToeRules(:final timer) => [
      sumTicTacToe,
      if (timer > 0) sumTurns('$timer'),
    ],
    RungRules(:final isDouble, :final target, :final timer) => [
      isDouble ? rngDouble : rngSingle,
      target == 0 ? sumOneHand : sumTo('$target'),
      if (timer > 0) sumTurns('$timer'),
    ],
    CallBreakRules(:final hands, :final timer) => [
      sumHands(hands),
      if (timer > 0) sumTurns('$timer'),
    ],
    BluffRules(:final timer) => [sumBluff, if (timer > 0) sumTurns('$timer')],
    ArcheryRules(:final isFar, :final rounds, :final timer) => [
      isFar ? sumArcLong : sumArcShort,
      arcRounds(rounds),
      if (timer > 0) sumShots('$timer'),
    ],
    KatRules() => [
      morris('${rules.pieces}'),
      if (!rules.isSmallest) ...[
        rules.fly ? sumFly : sumNoFly,
        ...switch (rules.take) {
          KatTake.protect => const <String>[],
          KatTake.always => [sumTakeAny],
          KatTake.strict => [sumTakeNever],
        },
        if (rules.doubleTake) sumDouble,
      ],
      if (rules.timer > 0) sumMoves('${rules.timer}'),
    ],
  }.join(' · ');

  String snakesLevel(SnakesLevel level) => switch (level) {
    SnakesLevel.easy => levelEasy,
    SnakesLevel.medium => levelMedium,
    SnakesLevel.hard => levelHard,
  };
}
