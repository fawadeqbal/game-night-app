import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// How a game is played with [rules], over whatever is on the screen.
Future<void> showHowToSheet(BuildContext context, GameRules rules) =>
    showGameSheet(
      context,
      builder: (context) => GameSheet(
        title: AppLocalizations.of(context).titleRules,
        onClose: Navigator.of(context).pop,
        child: HowToPlay(rules),
      ),
    );

/// Opens [showHowToSheet] from the bar at the top. Not there for a game this
/// build can't play.
class HowToButton extends StatelessWidget {
  const HowToButton(this.rules, {super.key});

  final GameRules rules;

  @override
  Widget build(BuildContext context) => playGames.containsKey(rules.game)
      ? FeltButton(
          label: AppLocalizations.of(context).titleRules,
          icon: const GameIcon(GameIcons.help),
          showLabel: false,
          onPressed: () => unawaited(showHowToSheet(context, rules)),
        )
      : const SizedBox.shrink();
}

/// The rules of one game, step by step.
class HowToPlay extends StatelessWidget {
  const HowToPlay(this.rules, {super.key});

  final GameRules rules;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final game = rules.game;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x16,
      children: [
        Row(
          spacing: Space.x8,
          children: [
            GameArt(game.look, width: 32),
            Expanded(child: SheetSubject(words.gameName(game))),
          ],
        ),
        ...?playGames[game]?.howTo(rules, words),
      ],
    );
  }
}

/// The rules of every game, from the menu.
class HowToScreen extends StatefulWidget {
  const HowToScreen({super.key});

  @override
  State<HowToScreen> createState() => _HowToScreenState();
}

class _HowToScreenState extends State<HowToScreen> {
  GameKind _game = playGames.keys.first;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GamePage(
      title: words.titleRules,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          if (playGames.length > 1)
            FeltPills(
              options: {
                for (final game in playGames.keys) game: words.gameName(game),
              },
              value: _game,
              onChanged: (game) => setState(() => _game = game),
            ),
          GameCard(child: HowToPlay(RuleChoices.startOf(_game))),
        ],
      ),
    );
  }
}
