import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Archery as this room plays it.
List<RuleStep> archeryHowTo(ArcheryRules rules, AppLocalizations words) => [
  RuleStep(
    picture: const GameIcon(GameIcons.playHand),
    title: words.howArcAimTitle,
    text: words.howArcAim,
  ),
  RuleStep(
    picture: const SightRing(),
    title: words.howArcSwayTitle,
    text: words.howArcSway,
  ),
  RuleStep(
    picture: const WindArrow(across: 3),
    title: words.howArcWindTitle,
    text: words.howArcWind,
  ),
  RuleStep(
    picture: const TargetFace(size: 40),
    title: words.howArcPointsTitle,
    text: words.howArcPoints,
  ),
  RuleStep(
    picture: const TargetFace(size: 26),
    title: words.howArcRoundTitle,
    text: words.howArcRound(
      '${rules.rounds}',
      '${ArcheryState.distanceIn(rules, 1)}',
      '${ArcheryState.distanceIn(rules, rules.rounds)}',
    ),
  ),
  RuleStep(
    picture: const GameIcon(GameIcons.trophy),
    title: words.howArcLevelTitle,
    text: words.howArcLevel,
  ),
  if (rules.timer > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.clock),
      title: words.howArcClockTitle('${rules.timer}'),
      text: words.howArcClock,
    ),
];
