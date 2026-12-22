import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Kat as this room plays it.
List<RuleStep> katHowTo(KatRules rules, AppLocalizations words) => [
  if (rules.isSmallest) ..._small(words) else ..._full(rules, words),
  RuleStep(
    picture: const GameIcon(GameIcons.playHand),
    title: words.howDrawTitle,
    text: rules.quietLimit > 0
        ? words.howDraw('${rules.quietLimit}')
        : words.howDrawRep,
  ),
  if (rules.timer > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.clock),
      title: words.howMoveClockTitle('${rules.timer}'),
      text: words.howMoveClock,
    ),
];

List<RuleStep> _small(AppLocalizations words) => [
  RuleStep(
    picture: const KatPicture(light: [0, 1, 2], dark: [4, 6], hasRow: true),
    title: words.howKatRowTitle,
    text: words.howKatRow,
  ),
  RuleStep(
    picture: const KatPicture(light: [0], dark: [8], open: [2]),
    title: words.howKatPlaceTitle,
    text: words.howKatPlaceSmall,
  ),
  RuleStep(
    picture: const KatPicture(light: [3], open: [0, 6]),
    title: words.howSlideTitle,
    text: words.howSlideSmall,
  ),
];

List<RuleStep> _full(KatRules rules, AppLocalizations words) => [
  RuleStep(
    picture: const KatPicture(light: [0, 1, 4, 8], dark: [2, 6]),
    title: words.howKatGoalTitle,
    text: words.howKatGoal,
  ),
  RuleStep(
    picture: const KatPicture(light: [0], dark: [8], open: [2]),
    title: words.howKatPlaceTitle,
    text: words.howKatPlace('${rules.pieces}'),
  ),
  RuleStep(
    picture: const KatPicture(light: [0, 1, 2], dark: [4, 6], hasRow: true),
    title: words.howKatTitle,
    text: rules.doubleTake ? words.howKatDouble : words.howKat,
  ),
  RuleStep(
    picture: const KatPicture(dark: [4], taken: [4]),
    title: words.howTakeTitle,
    text: switch (rules.take) {
      KatTake.protect => words.howTakeProtect,
      KatTake.always => words.howTakeAlways,
      KatTake.strict => words.howTakeStrict,
    },
  ),
  RuleStep(
    picture: const KatPicture(light: [3], open: [0, 6]),
    title: words.howSlideTitle,
    text: words.howSlide,
  ),
  if (rules.fly)
    RuleStep(
      picture: const KatPicture(light: [0, 1, 6], open: [2, 5, 8]),
      title: words.howFlyTitle,
      text: words.howFly,
    ),
  if (rules.pieces == 12)
    RuleStep(
      picture: const KatPicture(light: [0, 4, 8]),
      title: words.howCornersTitle,
      text: words.howCorners,
    ),
];
