import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/making.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/new_room/new_room.dart';
import 'package:game_night/features/rules/rules_sheet.dart';
import 'package:game_night/features/tables/choose_table.dart';
import 'package:game_night/features/tables/table_row.dart';
import 'package:game_night/features/wallet/wallet_action.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The chosen game, who can join, what it is for, and the rules in one line.
class NewRoomScreen extends ConsumerStatefulWidget {
  const NewRoomScreen(this.game, {super.key});

  final GameKind game;

  static const double maxWidth = 680;

  @override
  ConsumerState<NewRoomScreen> createState() => _NewRoomScreenState();
}

class _NewRoomScreenState extends ConsumerState<NewRoomScreen> with Submitting {
  final _name = TextEditingController();

  NewRoomNotifier get _setup => ref.read(newRoomProvider.notifier);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isNotEmpty) return;
    final player = ref.read(accountProvider)?.name ?? '';
    _name.text =
        ref.read(newRoomProvider).name ??
        AppLocalizations.of(context).roomNameOf(player);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create(int? stake) async {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    Made? made;
    await submit(() async {
      final result = await _setup.create(
        widget.game,
        name: _name.text.trim(),
        stake: stake,
      );
      made = result.valueOrNull;
      return result;
    });
    final room = made;
    if (room == null) return;
    if (room.price case final failure?) {
      toasts.show(words.stakeFailed(words.problem(failure)), ToastKind.error);
    } else if (room.public case final failure?) {
      toasts.show(words.publicFailed(words.problem(failure)), ToastKind.error);
    }
    navigation.replace(AppScreen.room.location(room.code));
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final setup = ref.watch(newRoomProvider);
    final game = widget.game;
    final rules = setup.rulesOf(game);
    final table = _TableChoice.of(ref, setup, game);
    final entry = CoinText.amount(table.stake ?? 0, isStake: true);
    final detail = table.stake == null
        ? words.friendlyNow
        : words.coinTableEntry(entry);
    return GamePage(
      title: words.titleNewRoom,
      onBack: AppNavigation.of(context).back,
      actions: const [WalletAction()],
      maxWidth: NewRoomScreen.maxWidth,
      dock: ActionDock(
        note: words.rulesLater,
        child: DockButton(
          label: words.createRoom,
          detail: CoinText(detail),
          detailLabel: CoinText.plain(detail),
          busyLabel: isBusy ? words.creatingRoom : null,
          onPressed: table.canAfford
              ? () => unawaited(_create(table.stake))
              : null,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          if (problem case final problem?) GameCard(child: Notice(problem)),
          StepCard(
            number: 1,
            title: words.stepGame,
            children: [
              ChosenRow(
                picture: GameArt(game.look),
                title: words.gameName(game),
                detail: words.gameAbout(game),
                actionLabel: words.change,
                onAction: () =>
                    AppNavigation.of(context).open(AppScreen.play.path),
              ),
              GameField(
                isBare: true,
                label: words.roomNameLabel,
                icon: GameIcons.pen,
                controller: _name,
                maxLength: 40,
                action: TextInputAction.done,
                onChanged: _setup.setName,
              ),
            ],
          ),
          StepCard(
            number: 2,
            title: words.stepSettings,
            children: [
              LabeledField(
                label: words.whoCanJoin,
                isLarge: true,
                gap: Space.x6,
                child: SplitChoice(
                  options: {
                    true: (GameIcons.resultGlobe, words.publicRoom),
                    false: (GameIcons.lock, words.inviteOnly),
                  },
                  value: setup.isPublic,
                  onChanged: (isPublic) => _setup.setPublic(isPublic: isPublic),
                ),
              ),
              LabeledField(
                label: words.playFor,
                isLarge: true,
                child: _PlayFor(table),
              ),
              ChosenRow.setting(
                picture: const GameIcon(GameIcons.swipeRules),
                title: words.rules,
                detail: words.rulesLine(rules),
                actionLabel: words.customize,
                onAction: () => unawaited(
                  showRulesSheet(
                    context,
                    rules: rules,
                    onSaved: _setup.setRules,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Whether the room is for coins, and at which table.
@immutable
final class _TableChoice {
  const _TableChoice({
    required this.game,
    required this.stakes,
    required this.coins,
    required this.isGuest,
    required this.stake,
  });

  factory _TableChoice.of(WidgetRef ref, NewRoom setup, GameKind game) {
    final stakes = ref.watch(configProvider).stakesOf(game);
    final coins = ref.watch(progressProvider).value?.value.balance.coins ?? 0;
    final isGuest = ref.watch(accountProvider)?.isGuest ?? true;
    final isForCoins = setup.isForCoins && !isGuest && stakes.isNotEmpty;
    return _TableChoice(
      game: game,
      stakes: stakes,
      coins: coins,
      isGuest: isGuest,
      stake: isForCoins ? setup.stakeFor(stakes, coins) : null,
    );
  }

  final GameKind game;
  final List<int> stakes;
  final int coins;
  final bool isGuest;

  /// Null for a friendly room.
  final int? stake;

  bool get canAfford => (stake ?? 0) <= coins;
}

class _PlayFor extends ConsumerWidget {
  const _PlayFor(this.table);

  final _TableChoice table;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final setup = ref.read(newRoomProvider.notifier);
    if (table.isGuest) {
      return AppNavigation.of(context).open(AppScreen.save.path);
    }
    if (table.stake == null) setup.playFor(coins: true);
    final stake = await chooseTable(
      context,
      game: table.game,
      stakes: table.stakes,
      initial: ref.read(newRoomProvider).stakeFor(table.stakes, table.coins),
    );
    if (stake != null) setup.playFor(coins: true, stake: stake);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final stake = table.stake;
    final hasTables = table.stakes.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x8,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x10,
            children: [
              Expanded(
                child: ModeTile(
                  picture: const Text('🤝'),
                  title: words.friendly,
                  detail: words.friendlyNote,
                  isChosen: stake == null,
                  onPressed: () =>
                      ref.read(newRoomProvider.notifier).playFor(coins: false),
                ),
              ),
              Expanded(
                child: ModeTile(
                  picture: table.isGuest
                      ? const GameIcon(GameIcons.ecoicLock)
                      : const Text('🪙'),
                  title: words.coinTable,
                  detail: table.isGuest
                      ? words.saveFirst
                      : hasTables
                      ? words.coinTableNote
                      : words.noCoinTables,
                  isLocked: table.isGuest,
                  isChosen: stake != null,
                  onPressed: table.isGuest || hasTables
                      ? () => unawaited(_pick(context, ref))
                      : null,
                ),
              ),
            ],
          ),
        ),
        if (stake != null) ...[
          CoinTableRow(
            game: table.game,
            stake: stake,
            onPressed: () => unawaited(_pick(context, ref)),
          ),
          SmallNote(
            [
              words.stakeNote(NumberFormat.decimalPattern().format(stake)),
              if (!table.canAfford) words.topUpFirst,
            ].join(' '),
          ),
        ],
      ],
    );
  }
}
