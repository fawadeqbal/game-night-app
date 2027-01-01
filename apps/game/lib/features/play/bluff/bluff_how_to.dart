import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Bluff as this room plays it.
List<RuleStep> bluffHowTo(BluffRules rules, AppLocalizations words) => [
  RuleStep(
    picture: const CardsPicture([null, null, null]),
    title: words.howBlfSayTitle,
    text: words.howBlfSay,
  ),
  RuleStep(
    picture: CardsPicture([null, PlayingCard.of('KH'), null], chosen: 1),
    title: words.howBlfSameTitle,
    text: words.howBlfSame,
  ),
  RuleStep(
    picture: CardsPicture([
      PlayingCard.of('KS'),
      PlayingCard.of('4D'),
    ], chosen: 1),
    title: words.howBlfCallTitle,
    text: words.howBlfCall,
  ),
  RuleStep(
    picture: const GameIcon(GameIcons.resultCheck),
    title: words.howBlfPassTitle,
    text: words.howBlfPass,
  ),
  RuleStep(
    picture: const GameIcon(GameIcons.trophy),
    title: words.howBlfWinTitle,
    text: words.howBlfWin,
  ),
  if (rules.timer > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.clock),
      title: words.howCrdClockTitle('${rules.timer}'),
      text: words.howCrdClock,
    ),
];
