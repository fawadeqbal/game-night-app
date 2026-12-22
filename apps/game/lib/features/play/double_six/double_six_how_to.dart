import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Double six as this room plays it: what is turned off isn't there.
List<RuleStep> doubleSixHowTo(DoubleSixRules rules, AppLocalizations words) {
  final dice = rules.dice;
  List<int> six() => List.filled(dice, 6);
  return [
    RuleStep(
      picture: RuleDice([
        [5, if (dice > 1) 3],
      ]),
      title: words.howRollTitle(dice),
      text: words.howRoll(rules.results),
    ),
    RuleStep(
      picture: RuleDice([six()]),
      title: words.howSixTitle(dice),
      text: words.howSix(dice),
    ),
    RuleStep(
      picture: RuleDice([six(), six(), six()], isCancelled: true),
      title: words.howThreeTitle,
      text: words.howThree(dice),
    ),
    RuleStep(
      picture: const GameIcon(GameIcons.playFlag),
      title: words.howTargetTitle,
      text: words.howTarget,
    ),
    RuleStep(
      picture: const GameIcon(GameIcons.trophy),
      title: words.howChaseTitle,
      text: words.howChase,
    ),
    RuleStep(
      picture: const GameIcon(GameIcons.playRedo),
      title: words.howTieTitle,
      text: words.howTie,
    ),
    if (rules.timer > 0)
      RuleStep(
        picture: const GameIcon(GameIcons.clock),
        title: words.howClockTitle('${rules.timer}'),
        text: words.howClock,
      ),
    if (rules.rerolls > 0)
      RuleStep(
        picture: const GemIcon(size: 34),
        title: words.howRerollTitle,
        text: words.howReroll('${RuleChoices.rerollGems}', rules.rerolls),
      ),
  ];
}
