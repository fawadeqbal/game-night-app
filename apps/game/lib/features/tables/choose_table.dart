import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/wallet/wallet_action.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the coin tables of [game] over the screen. Gives the stake of the
/// one the player picks, or null when they go back.
Future<int?> chooseTable(
  BuildContext context, {
  required GameKind game,
  required List<int> stakes,
  required int initial,
}) => Navigator.of(context).push<int>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _ChooseTable(game: game, stakes: stakes, initial: initial),
  ),
);

class _ChooseTable extends ConsumerStatefulWidget {
  const _ChooseTable({
    required this.game,
    required this.stakes,
    required this.initial,
  });

  final GameKind game;
  final List<int> stakes;
  final int initial;

  @override
  ConsumerState<_ChooseTable> createState() => _ChooseTableState();
}

class _ChooseTableState extends ConsumerState<_ChooseTable> {
  static const double _leastHeight = 380;

  late int _stake = widget.initial;

  int get _coins => ref.read(progressProvider).value?.value.balance.coins ?? 0;

  void _choose() {
    if (_stake <= _coins) return Navigator.of(context).pop(_stake);
    ref
        .read(toastsProvider.notifier)
        .show(AppLocalizations.of(context).needCoinsHelp(_number(_stake)));
  }

  static String _number(int coins) =>
      NumberFormat.decimalPattern().format(coins);

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final coins = ref.watch(progressProvider).value?.value.balance.coins ?? 0;
    final isLocked = _stake > coins;
    final detail = isLocked
        ? words.needCoins(_number(_stake))
        : words.entryAndWin(
            CoinText.amount(_stake),
            CoinText.amount(_stake * 2, canGrow: widget.game.canPotGrow),
          );
    return GamePage(
      title: words.chooseTable,
      onBack: () => Navigator.of(context).pop(),
      actions: const [WalletAction()],
      leastHeight: _leastHeight,
      dock: ActionDock(
        child: DockButton(
          label: isLocked ? words.locked : words.chooseThisTable,
          detail: CoinText(detail),
          detailLabel: CoinText.plain(detail),
          isLocked: isLocked,
          onPressed: _choose,
        ),
      ),
      child: CoinTableDeck(
        game: widget.game,
        stakes: widget.stakes,
        coins: coins,
        initial: widget.initial,
        onChanged: (stake) => setState(() => _stake = stake),
        onTap: _choose,
      ),
    );
  }
}

/// The coin tables side by side, and how far the next one is.
class CoinTableDeck extends ConsumerWidget {
  const CoinTableDeck({
    required this.game,
    required this.stakes,
    required this.coins,
    required this.initial,
    required this.onChanged,
    required this.onTap,
    super.key,
  });

  final GameKind game;
  final List<int> stakes;

  /// What the player has. A table that needs more is locked.
  final int coins;
  final int initial;
  final ValueChanged<int> onChanged;

  /// A tap on the table in the middle.
  final VoidCallback onTap;

  static const double _coin = 17;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final config = ref.watch(configProvider);
    final next = stakes.where((stake) => stake > coins).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        Expanded(
          child: CardDeck(
            count: stakes.length,
            initial: stakes.indexOf(initial),
            hasStatus: next != null,
            onChanged: (i) => onChanged(stakes[i]),
            onTap: (_) => onTap(),
            cardBuilder: (context, i, {required current}) =>
                _card(words, config, stakes[i], isCurrent: current),
          ),
        ),
        if (next != null)
          GoalStrip(
            text: words.winMoreToOpen(
              NumberFormat.decimalPattern().format(next - coins),
              config.lookOf(next).name,
            ),
            progress: coins / next,
          ),
      ],
    );
  }

  Widget _card(
    AppLocalizations words,
    AppConfig config,
    int stake, {
    required bool isCurrent,
  }) {
    final look = config.lookOf(stake);
    final tier = config.tierOf(stake);
    final isLocked = stake > coins;
    final short = NumberFormat.decimalPattern().format(stake - coins);
    return TableCard(
      name: look.name,
      tagline: look.tagline,
      emblem: Text(look.icon, style: GameType.body(FontSizes.h2, height: 1)),
      light: Color(look.light),
      dark: Color(look.dark),
      art: CoinTableArt(
        light: Color(look.light),
        dark: Color(look.dark),
        tier: tier,
        game: game.look,
      ),
      numbers: (
        TableNumber(
          words.entry,
          CoinText(CoinText.amount(stake), coinSize: _coin),
        ),
        TableNumber(
          words.prize,
          CoinText(
            CoinText.amount(stake * 2, canGrow: game.canPotGrow),
            coinSize: _coin,
          ),
        ),
      ),
      current: isCurrent,
      grand: tier >= CoinTableArt.grandTier,
      locked: isLocked,
      status: isLocked ? Text(words.winMore(short)) : null,
    );
  }
}
