import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/locker/balance.dart';
import 'package:game_night/features/locker/buy_buttons.dart';
import 'package:game_night/features/locker/locker_copies.dart';
import 'package:game_night/features/locker/look_buttons.dart';
import 'package:game_night/features/locker/look_picture.dart';
import 'package:game_night/features/locker/try_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Every look and item there is: to try on, buy and use.
class LockerScreen extends ConsumerStatefulWidget {
  const LockerScreen(this.address, {super.key});

  /// Which kind to open with, such as `theme`.
  final String? address;

  @override
  ConsumerState<LockerScreen> createState() => _LockerScreenState();
}

class _LockerScreenState extends ConsumerState<LockerScreen> {
  static const _items = 'items';

  /// Null for the items.
  late LookKind? _kind = _kindOf(widget.address);

  static LookKind? _kindOf(String? address) => address == _items
      ? null
      : LookKind.values.asNameMap()[address] ?? LookKind.dice;

  @override
  void didUpdateWidget(LockerScreen old) {
    super.didUpdateWidget(old);
    if (old.address != widget.address) _kind = _kindOf(widget.address);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final kind = _kind;
    return GamePage(
      title: words.titleLocker,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      actions: const [BalanceButton()],
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(pricesProvider.notifier).refresh(),
      ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          ScrollPills<LookKind?>(
            options: {
              for (final kind in LookKind.values) kind: words.lookKind(kind),
              null: words.kindItems,
            },
            value: kind,
            onChanged: (kind) => setState(() => _kind = kind),
          ),
          if (kind == null) const _Items() else _Looks(kind),
          FeltButtonRow([
            FeltButton(
              label: words.lockerInventory,
              icon: const GameIcon(GameIcons.menuBag),
              onPressed: () => navigation.open(AppScreen.inventory.path),
            ),
            FeltButton(
              label: words.lockerDaily,
              icon: const GameIcon(GameIcons.gift),
              onPressed: () =>
                  navigation.open(AppScreen.activities.location('daily')),
            ),
          ]),
          FeltNote(words.lockerNote),
        ],
      ),
    );
  }
}

/// How many tiles fit next to each other.
int lockerColumns(BuildContext context) => isLargeText(context) ? 1 : 2;

class _Looks extends ConsumerWidget {
  const _Looks(this.kind);

  final LookKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final looks = ref.watch(lockerProvider(kind));
    if (looks == null) return const LoadingArea(height: 184);
    return TileGrid(
      columns: lockerColumns(context),
      children: [
        for (final item in looks)
          LookTile(
            key: ValueKey(item.look),
            picture: LookPicture(kind, item.id),
            name: words.lookName(kind, item.id),
            note: lookNote(words, item),
            isInUse: item.isInUse,
            tryLabel: words.lookTry(words.lookName(kind, item.id)),
            onTry: () => unawaited(showTrySheet(context, kind, item.id)),
            actions: [LookButtons(item)],
          ),
      ],
    );
  }
}

class _Items extends ConsumerWidget {
  const _Items();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final prices = ref.watch(pricesProvider).value?.items;
    final mine = ref.watch(progressProvider).value?.value.items;
    final store = ref.read(servicesProvider).store;
    final toasts = ref.read(toastsProvider.notifier);
    if (prices == null || mine == null) return const LoadingArea(height: 184);
    return TileGrid(
      columns: lockerColumns(context),
      children: [
        for (final item in LockerItem.values)
          if ((prices[item.id], words.lockerItem(item)) case (
            final price,
            (final emoji, final name, final note),
          ))
            LookTile(
              key: ValueKey(item),
              picture: EmojiPicture(emoji, count: '×${mine[item.id] ?? 0}'),
              name: name,
              note: note,
              actions: [
                BuyButtons(
                  coins: price?.coins,
                  gems: price?.gems,
                  onBuy: ({required withGems}) =>
                      store.buyItem(item.id, withGems: withGems),
                  onBought: () =>
                      toasts.show(words.itemBought(name), ToastKind.ok),
                ),
              ],
            ),
      ],
    );
  }
}
