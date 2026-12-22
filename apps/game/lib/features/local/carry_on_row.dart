import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/features/local/local_save.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:game_night/features/local/local_words.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The game on this phone that was left before its end, to go on with. Takes
/// no room when there is none.
class CarryOnRow extends ConsumerWidget {
  const CarryOnRow(this.mode, {this.game, super.key});

  final LocalMode mode;

  /// Null for the newest of all games.
  final GameKind? game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(localSavesProvider);
    final save = ref.read(localSavesProvider.notifier).find(mode, game);
    if (save == null) return const SizedBox.shrink();
    final words = AppLocalizations.of(context);
    final LocalTable(:rules, :players) = save.table;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.x14),
      child: GameCard(
        padding: const EdgeInsets.all(Space.x12),
        child: ChosenRow(
          picture: GameArt(rules.game.look),
          title: words.gameName(rules.game),
          detail: words.halfPlayed(
            words.listed(players.map((player) => player.name)),
          ),
          actionLabel: words.carryOn,
          onAction: () {
            ref.read(localTableProvider.notifier).sitDown(save.table);
            AppNavigation.of(context)
                .open(mode.screen.location(LocalModeLook.game));
          },
        ),
      ),
    );
  }
}
