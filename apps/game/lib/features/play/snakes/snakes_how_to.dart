import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Snakes and ladders as this room plays it.
List<RuleStep> snakesHowTo(SnakesRules rules, AppLocalizations words) => [
  RuleStep(
    picture: PawnPicture(PlayerAvatar.seatColor(0)),
    title: words.tagSnakes,
    text: words.howRace,
  ),
  RuleStep(
    picture: const LadderPicture(),
    title: words.howLadderTitle,
    text: words.howLadder('${SnakesBoard.ladders.length}'),
  ),
  RuleStep(
    picture: const SnakePicture(),
    title: words.howSnakeTitle,
    text: words.howSnake('${SnakesBoard.snakes(rules.level).length}'),
  ),
  if (rules.sixRollsAgain)
    RuleStep(
      picture: const RuleDice([
        [6],
      ]),
      title: words.howSixTitle(1),
      text: words.howSnkSix,
    ),
  RuleStep(
    picture: const GameIcon(GameIcons.playFlag),
    title: rules.exact ? words.howExactTitle : words.sumAny,
    text: rules.exact ? words.howExact : words.howAny,
  ),
  RuleStep(
    picture: const GameIcon(GameIcons.podium),
    title: words.howRaceOnTitle,
    text: words.howRaceOn,
  ),
  if (rules.timer > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.clock),
      title: words.howClockTitle('${rules.timer}'),
      text: words.howClock,
    ),
];
