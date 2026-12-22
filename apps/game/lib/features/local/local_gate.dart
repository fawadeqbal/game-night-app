import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/games/pick_game_page.dart';
import 'package:game_night/features/local/carry_on_row.dart';
import 'package:game_night/features/local/local_game_screen.dart';
import 'package:game_night/features/local/local_save.dart';
import 'package:game_night/features/local/local_setup.dart';
import 'package:game_night/features/local/local_setup_screen.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/local/local_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A game on this phone alone: choosing it, setting it up, and playing it,
/// whichever the address says.
class LocalGate extends ConsumerWidget {
  const LocalGate(this.mode, this.step, {super.key});

  final LocalMode mode;

  /// A game to set up, or [LocalModeLook.game] to play.
  final String? step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (step == LocalModeLook.game &&
        ref.watch(localTableProvider)?.mode == mode) {
      return const LocalGameScreen();
    }
    final config = ref.watch(configProvider);
    final games = [
      for (final game in config.gamesFor(PlayMode.cpu))
        if (playGames.containsKey(game)) game,
    ];
    final game = GameKind.fromId(step ?? '');
    if (games.contains(game)) return LocalSetupScreen(mode, game!);
    final words = AppLocalizations.of(context);
    ref.watch(localSavesProvider);
    final hasSave = ref.read(localSavesProvider.notifier).find(mode) != null;
    return PickGamePage(
      title: mode.title(words),
      note: mode.pickNote(words),
      headers: [
        if (hasSave) CarryOnRow(mode),
        if (mode == LocalMode.onePhone &&
            !ref.watch(servicesProvider).isInBrowser)
          const _OwnPhones(),
      ],
      games: games,
      initial: ref.read(localSetupProvider).game,
      numbersOf: (_) => mode.facts(words),
      nextOf: (name) => mode.pickNext(words, name),
      onNext: (game) {
        ref.read(localSetupProvider.notifier).choose(game);
        AppNavigation.of(context).open(mode.screen.location(game.id));
      },
    );
  }
}

/// The other way to play without internet, for friends who each have a phone.
class _OwnPhones extends StatelessWidget {
  const _OwnPhones();

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.x14),
      child: GameCard(
        padding: const EdgeInsets.all(Space.x12),
        child: ChosenRow(
          picture: const GameIcon(GameIcons.cupUsers),
          title: words.nearbyOwnPhones,
          detail: words.nearbyOwnPhonesNote,
          actionLabel: words.open,
          onAction: () => AppNavigation.of(context).open(AppScreen.nearby.path),
        ),
      ),
    );
  }
}
