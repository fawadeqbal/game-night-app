import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/wallet/wallet_action.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// What the players of a table play for together.
@immutable
final class TablePot {
  const TablePot({required this.players, required this.canGrow});

  /// Two players put coins in, or more in a [game] for more.
  TablePot.start(GameKind game) : this(players: 2, canGrow: game.canPotGrow);

  /// How many put coins in as it stands.
  final int players;

  /// More players may still come.
  final bool canGrow;

  /// The prize for one [stake], for a `CoinText`.
  String of(int stake, {bool isShort = false}) =>
      CoinText.amount(stake * players, canGrow: canGrow, isStake: isShort);
}

/// Opens the coin tables of [game] over the screen. Gives the stake of the
/// one the player picks, or null when they go back. [stakes] with a 0 has the
/// free table too. In a [room] the pot is that of its players. [isFee] says
/// that it is what a tournament costs to enter.
Future<int?> chooseTable(
  BuildContext context, {
  required GameKind game,
  required List<int> stakes,
  required int initial,
  TablePot? room,
  bool isFee = false,
}) => Navigator.of(context).push<int>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _ChooseTable(
      game: game,
      stakes: stakes,
      initial: initial,
      room: room,
      isFee: isFee,
    ),
  ),
);

class _ChooseTable extends ConsumerStatefulWidget {
  const _ChooseTable({
    required this.game,
    required this.stakes,
    required this.initial,
    required this.isFee,
    this.room,
  });

  final GameKind game;
  final List<int> stakes;
  final int initial;
  final bool isFee;
  final TablePot? room;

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
    final isRoom = widget.room != null;
    final pot = widget.room ?? TablePot.start(widget.game);
    final detail = isLocked
        ? words.needCoins(_number(_stake))
        : _stake == 0
        ? words.noEntry
        : isRoom
        ? words.entryEachAndPot(CoinText.amount(_stake), pot.of(_stake))
        : words.entryAndWin(CoinText.amount(_stake), pot.of(_stake));
    return GamePage(
      title: widget.isFee
          ? words.cupFee
          : isRoom
          ? words.changeTable
          : words.chooseTable,
      onBack: () => Navigator.of(context).pop(),
      actions: const [WalletAction()],
      onRefresh: () => refreshAll(ref),
      leastHeight: _leastHeight,
      dock: ActionDock(
        child: DockButton(
          label: isLocked
              ? words.locked
              : widget.isFee
              ? (_stake == 0 ? words.cupMakeFree : words.cupUseFee)
              : _stake == 0
              ? words.useFreeTable
              : isRoom
              ? words.useThisTable
              : words.chooseThisTable,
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
        pot: pot,
        potLabel: isRoom ? words.pot : words.prize,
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
    required this.pot,
    required this.potLabel,
    required this.onChanged,
    required this.onTap,
    this.traffic = const {},
    super.key,
  });

  final GameKind game;
  final List<int> stakes;

  /// What the player has. A table that needs more is locked.
  final int coins;
  final int initial;
  final TablePot pot;
  final String potLabel;
  final ValueChanged<int> onChanged;

  /// A tap on the table in the middle.
  final VoidCallback onTap;

  /// Who is at each table now, where that matters.
  final Map<int, TableTraffic> traffic;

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
            hasStatus: next != null || traffic.isNotEmpty,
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

  static int _countAt(TableTraffic? table) =>
      table == null ? 0 : table.playing + table.waiting;

  /// The table with the most people at it, or null when nobody plays.
  int? get _busiest {
    final open = stakes.where((stake) => _countAt(traffic[stake]) > 0);
    return open.isEmpty
        ? null
        : open.reduce(
            (best, stake) => _countAt(traffic[stake]) > _countAt(traffic[best])
                ? stake
                : best,
          );
  }

  /// "3 playing · 1 waiting".
  Widget? _here(AppLocalizations words, int stake) {
    final table = traffic[stake];
    if (_countAt(table) == 0) return null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.x6,
      children: [
        const PulseDot(color: PulseDot.online),
        Flexible(
          child: Text(
            [
              if (table!.playing > 0) words.playingCount('${table.playing}'),
              if (table.waiting > 0) words.waitingCount('${table.waiting}'),
            ].join(' · '),
          ),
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
      name: stake == 0 ? words.freeTable : look.name,
      tagline: stake == 0 ? words.justForFun : look.tagline,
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
          stake == 0
              ? Text(words.free)
              : CoinText(CoinText.amount(stake), coinSize: _coin),
        ),
        TableNumber(
          potLabel,
          stake == 0
              ? Text(words.nothing)
              : CoinText(pot.of(stake), coinSize: _coin),
        ),
      ),
      current: isCurrent,
      grand: tier >= CoinTableArt.grandTier,
      locked: isLocked,
      status: isLocked ? Text(words.winMore(short)) : _here(words, stake),
      ribbon: !isLocked && stake == _busiest ? words.popular : null,
    );
  }
}
