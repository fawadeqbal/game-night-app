import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';

CardsPicture _cards(String codes, {int? chosen}) => CardsPicture([
  for (final code in codes.split(' ')) PlayingCard.of(code),
], chosen: chosen);

/// Rung as this room plays it.
List<RuleStep> rungHowTo(RungRules rules, AppLocalizations words) => [
  RuleStep(
    picture: const GameIcon(GameIcons.resultLobby),
    title: words.howRngTeamsTitle,
    text: words.howRngTeams,
  ),
  RuleStep(
    picture: const SuitSign(CardSuit.spades, size: 40),
    title: words.howRngCallTitle,
    text: words.howRngCall,
  ),
  RuleStep(
    picture: _cards('7H KH 2S', chosen: 2),
    title: words.howRngFollowTitle,
    text: words.howRngFollow,
  ),
  if (rules.isDouble)
    RuleStep(
      picture: const CardsPicture([null, null, null]),
      title: words.rngDouble,
      text: words.howRngDouble,
    ),
  RuleStep(
    picture: _cards('QS KS AS'),
    title: words.howRngWinTitle,
    text: rules.isDouble ? words.howRngWinDouble : words.howRngWin,
  ),
  if (rules.target > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.trophy),
      title: words.toPoints('${rules.target}'),
      text: words.howRngPoints,
    ),
  if (rules.timer > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.clock),
      title: words.howCrdClockTitle('${rules.timer}'),
      text: words.howCrdClock,
    ),
];
