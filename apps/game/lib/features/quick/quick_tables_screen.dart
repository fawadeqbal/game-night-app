import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/quick/quick_search.dart';
import 'package:game_night/features/quick/quick_table.dart';
import 'package:game_night/features/quick/search_screen.dart';
import 'package:game_night/features/quick/table_traffic.dart';
import 'package:game_night/features/tables/choose_table.dart';
import 'package:game_night/features/training/training_card.dart';
import 'package:game_night/features/training/training_offer.dart';
import 'package:game_night/features/wallet/wallet_action.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';

/// The coin tables of a game to find an opponent at. Every table is ranked. A
/// game without them has the free table.
/// The search takes this screen's place, so Back is always one step.
class QuickTablesScreen extends ConsumerStatefulWidget {
  const QuickTablesScreen(this.game, {super.key});

  final GameKind game;

  @override
  ConsumerState<QuickTablesScreen> createState() => _QuickTablesScreenState();
}

class _QuickTablesScreenState extends ConsumerState<QuickTablesScreen> {
  static const double _short = 700;

  /// Room for the deck, more with larger text.
  double _leastHeight(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(460) +
      (_game == GameKind.carrom ? HitTarget.button + Space.x10 : 0);

  /// The table in the middle, once the player moved the deck.
  int? _stake;

  GameKind get _game => widget.game;

  static String _number(int coins) =>
      NumberFormat.decimalPattern().format(coins);

  Future<void> _play(int stake, int coins, SnakesLevel? level) async {
    if (stake > coins) {
      return ref
          .read(toastsProvider.notifier)
          .show(AppLocalizations.of(context).needCoinsHelp(_number(stake)));
    }
    if (!await offerTraining(context, ref, _game) || !mounted) return;
    ref.read(quickChoiceProvider.notifier).choose(game: _game, stake: stake);
    ref
        .read(quickSearchProvider.notifier)
        .start(QuickTable(game: _game, stake: stake, level: level));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(quickSearchProvider, (_, search) {
      if (search case Search(isFound: true, :final code?)) {
        AppNavigation.of(context)
            .replace(AppScreen.room.location(code), isSeamless: true);
      }
    });
    final search = ref.watch(quickSearchProvider);
    if (search != null) return SearchScreen(search);

    final words = AppLocalizations.of(context);
    final config = ref.watch(configProvider);
    final choice = ref.watch(quickChoiceProvider);
    final coins = ref.watch(progressProvider).value?.value.balance.coins ?? 0;
    final stakes = config.quickStakesOf(_game);
    final rules = config.quickRulesOf(_game, level: choice.level);
    final level = QuickTable.levelIn(rules);
    final initial = stakes.isEmpty ? 0 : choice.stakeFor(stakes, coins);
    final stake = stakes.contains(_stake) ? _stake! : initial;
    final isLocked = stake > coins;
    final detail = isLocked
        ? words.winMoreToPlay(_number(stake - coins))
        : stake == 0
        ? words.freeTable
        : words.quickTableEntry(
            CoinText.amount(stake),
            config.lookOf(stake).name,
          );
    void play() => unawaited(_play(stake, coins, level));
    return GamePage(
      title: words.titleQuick,
      onBack: AppNavigation.of(context).back,
      actions: const [WalletAction()],
      onRefresh: () => refreshAll(ref, also: [tableTrafficProvider]),
      leastHeight: _leastHeight(context),
      dock: stakes.isEmpty
          ? null
          : ActionDock(
              // The deck needs the room more. The button says it is ranked.
              note: MediaQuery.sizeOf(context).height < _short
                  ? null
                  : stake == 0
                  ? words.quickFreeNote
                  : level == null
                  ? words.quickRankedNote
                  : words.quickRankedNoteBoard,
              child: DockButton(
                label: isLocked ? words.locked : words.playNow,
                detail: CoinText(detail),
                detailLabel: CoinText.plain(detail),
                isLocked: isLocked,
                onPressed: play,
              ),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          ChosenRow(
            picture: GameArt(_game.look),
            title: words.gameName(_game),
            detail: words.rulesLine(rules),
            actionLabel: words.change,
            onAction: () =>
                AppNavigation.of(context).open(AppScreen.quick.path),
          ),
          if (_game == GameKind.carrom) const Center(child: TrainingPill()),
          if (level != null)
            GameTabs(
              columns: SnakesLevel.values.length,
              tabs: {
                for (final level in SnakesLevel.values)
                  level: words.snakesLevel(level),
              },
              value: level,
              onChanged: (level) =>
                  ref.read(quickChoiceProvider.notifier).choose(level: level),
            ),
          if (stakes.isEmpty)
            FeltNote(words.noTablesOpen)
          else
            Expanded(
              child: CoinTableDeck(
                game: _game,
                stakes: stakes,
                coins: coins,
                initial: stake,
                pot: const TablePot(players: 2, canGrow: false),
                potLabel: words.prize,
                traffic: ref.watch(tableTrafficProvider(_game)),
                onChanged: (stake) => setState(() => _stake = stake),
                onTap: play,
              ),
            ),
        ],
      ),
    );
  }
}
