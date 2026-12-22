import 'package:flutter/widgets.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Carrom as this room plays it.
List<RuleStep> carromHowTo(CarromRules rules, AppLocalizations words) => [
  RuleStep(
    picture: const _Discs([CarromColor.white, CarromColor.black]),
    title: words.howCrmGoalTitle,
    text: words.howCrmGoal,
  ),
  RuleStep(
    picture: const GameIcon(GameIcons.playHand),
    title: words.howCrmAimTitle,
    text: words.howCrmAim,
  ),
  RuleStep(
    picture: const _Discs([CarromColor.white]),
    title: words.howCrmAgainTitle,
    text: words.howCrmAgain,
  ),
  RuleStep(
    picture: const _Discs([CarromColor.queen]),
    title: words.howCrmQueenTitle,
    text: words.howCrmQueen,
  ),
  RuleStep(
    picture: const CarromStrikerPicture(),
    title: words.howCrmFoulTitle,
    text: words.howCrmFoul,
  ),
  RuleStep(
    picture: const _Discs([CarromColor.queen, CarromColor.white]),
    title: words.howCrmLastTitle,
    text: words.howCrmLast,
  ),
  if (rules.players == 4)
    RuleStep(
      picture: const GameIcon(GameIcons.cupUsers),
      title: words.howCrmTeamTitle,
      text: words.howCrmTeam,
    ),
  if (rules.target > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.trophy),
      title: words.howCrmPointsTitle,
      text: words.howCrmPoints('${rules.target}'),
    ),
  if (rules.timer > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.clock),
      title: words.howCrmClockTitle('${rules.timer}'),
      text: words.shotTimeOn,
    ),
];

class _Discs extends StatelessWidget {
  const _Discs(this.colors);

  final List<CarromColor> colors;

  @override
  Widget build(BuildContext context) => FittedBox(
    child: Row(
      spacing: 2,
      children: [for (final color in colors) CarromDisc(color, size: 26)],
    ),
  );
}
