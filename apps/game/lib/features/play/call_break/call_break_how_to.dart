import 'package:flutter/widgets.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_render/gn_game_render.dart';

CardsPicture _cards(String codes, {int? chosen}) => CardsPicture([
  for (final code in codes.split(' ')) PlayingCard.of(code),
], chosen: chosen);

Widget _figure(String text, double size) => Text(
  text,
  style: GameType.display(size).copyWith(color: GameColors.onFelt),
);

/// Call Break as this room plays it.
List<RuleStep> callBreakHowTo(CallBreakRules rules, AppLocalizations words) => [
  RuleStep(
    picture: _figure('\u200E1–13', FontSizes.h2),
    title: words.howCbrCallTitle,
    text: words.howCbrCall,
  ),
  RuleStep(
    picture: const SuitSign(CardSuit.spades, size: 40),
    title: words.howCbrSpadesTitle,
    text: words.howCbrSpades,
  ),
  RuleStep(
    picture: _cards('9H JH KH', chosen: 2),
    title: words.howCbrBeatTitle,
    text: words.howCbrBeat,
  ),
  RuleStep(
    picture: _figure('4.1', FontSizes.h1),
    title: words.howCbrPointsTitle,
    text: words.howCbrPoints,
  ),
  RuleStep(
    picture: const GameIcon(GameIcons.trophy),
    title: words.howCbrWinTitle(rules.hands),
    text: words.howCbrWin,
  ),
  if (rules.timer > 0)
    RuleStep(
      picture: const GameIcon(GameIcons.clock),
      title: words.howCrdClockTitle('${rules.timer}'),
      text: words.howCrdClock,
    ),
];
