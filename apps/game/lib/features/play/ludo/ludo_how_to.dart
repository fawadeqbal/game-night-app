import 'package:flutter/widgets.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Ludo as this room plays it.
List<RuleStep> ludoHowTo(LudoRules rules, AppLocalizations words) => [
  RuleStep(
    picture: const LudoPiece(0, size: 46),
    title: words.howLudoOutTitle,
    text: words.howLudoOut,
  ),
  RuleStep(
    picture: const RuleDice([
      [6],
    ]),
    title: words.howLudoAgainTitle,
    text: words.howLudoAgain,
  ),
  RuleStep(
    picture: const LudoPiece(3, size: 46),
    title: words.howLudoBackTitle,
    text: words.howLudoBack,
  ),
  RuleStep(
    picture: const GameIcon(GameIcons.star),
    title: words.howLudoSafeTitle,
    text: words.howLudoSafe,
  ),
  RuleStep(
    picture: const LudoPicture(),
    title: words.howLudoHomeTitle,
    text: words.howLudoHome,
  ),
  if (rules.teams)
    RuleStep(
      picture: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [LudoPiece(0, size: 34), LudoPiece(2, size: 34)],
      ),
      title: words.howCrmTeamTitle,
      text: words.howLudoTeam,
    )
  else
    RuleStep(
      picture: const GameIcon(GameIcons.podium),
      title: words.howLudoWinTitle,
      text: words.howLudoWin,
    ),
  if (rules.timer > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.clock),
      title: words.howClockTitle('${rules.timer}'),
      text: words.howClock,
    ),
];
