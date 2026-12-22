import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/games/pick_game_page.dart';
import 'package:game_night/features/quick/quick_table.dart';
import 'package:game_night/features/quick/quick_tables_screen.dart';
import 'package:game_night/features/wallet/wallet_action.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Quick match: the tables of the game in the address, or first which game.
class QuickGate extends ConsumerWidget {
  const QuickGate(this.gameId, {super.key});

  final String? gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(configProvider).gamesFor(PlayMode.quick);
    final game = GameKind.fromId(gameId ?? '');
    return games.contains(game) ? QuickTablesScreen(game!) : _PickGame(games);
  }
}

class _PickGame extends ConsumerWidget {
  const _PickGame(this.games);

  final List<GameKind> games;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final busy = {for (final g in games) g: ref.watch(liveNowProvider(g))};
    String number(int? n) => n == null ? '–' : formatShort(n);
    return PickGamePage(
      onRefresh: () => refreshAll(ref),
      title: words.titleQuick,
      note: words.quickPickNote,
      games: games,
      initial: ref.read(quickChoiceProvider).game,
      popular: busiestOf(busy),
      actions: const [WalletAction()],
      numbersOf: (game) => (
        TableNumber(words.onlineCount, Text(number(busy[game]?.online))),
        TableNumber(words.searchingCount, Text(number(busy[game]?.searching))),
      ),
      nextOf: words.quickPickNext,
      onNext: (game) {
        ref.read(quickChoiceProvider.notifier).choose(game: game);
        AppNavigation.of(context).open(AppScreen.quick.location(game.id));
      },
    );
  }
}
