import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/locker/balance.dart';
import 'package:game_night/features/locker/locker_copies.dart';
import 'package:game_night/features/locker/look_grid.dart';
import 'package:game_night/features/store/box_offers.dart';
import 'package:game_night/features/store/box_sheets.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Everything the player owns, to use or put on.
class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final progress = ref.watch(progressProvider).value?.value;
    return GamePage(
      title: words.titleInventory,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      actions: const [BalanceButton()],
      onRefresh: () => refreshAll(ref),
      child: progress == null
          ? const LoadingArea(height: 184)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x14,
              children: [
                FeltHeading(
                  words.storeLuckyBoxes,
                  icon: GameIcons.gift,
                  trailing: FeltPill(
                    label: words.invMoreShort,
                    spokenLabel: words.invMore(words.storeLuckyBoxes),
                    icon: const GameIcon(GameIcons.kindPlus),
                    onPressed: () =>
                        navigation.open(AppScreen.store.location('boxes')),
                  ),
                ),
                _Boxes(progress.items),
                _Heading(
                  icon: GameIcons.kindItems,
                  title: words.kindItems,
                  address: 'items',
                ),
                _Items(progress),
                for (final kind in LookKind.values) _Kind(kind),
              ],
            ),
    );
  }
}

class _Boxes extends StatelessWidget {
  const _Boxes(this.items);

  final Map<String, int> items;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final mine = [
      for (final kind in BoxKind.values)
        if (items[kind.itemId] case final count? when count > 0) (kind, count),
    ];
    if (mine.isEmpty) {
      return NavCard(
        icon: GameIcons.gift,
        title: words.invNoBoxes,
        detail: words.invNoBoxesNote,
        onPressed: () =>
            AppNavigation.of(context).open(AppScreen.store.location('boxes')),
      );
    }
    return TileGrid(
      columns: lockerColumns(context),
      children: [
        for (final (kind, count) in mine)
          BoxCard(
            kind,
            key: ValueKey(kind),
            count: '×$count',
            action: GameButton(
              label: words.boxOpen,
              spokenLabel: words.boxOpenOf(words.box(kind).$2),
              kind: GameButtonKind.gold,
              fullWidth: true,
              onPressed: () => unawaited(showOpenBox(context, kind)),
            ),
          ),
      ],
    );
  }
}

/// A kind of thing, with the way to more of it.
class _Heading extends StatelessWidget {
  const _Heading({
    required this.icon,
    required this.title,
    required this.address,
    this.detail,
  });

  final GameIconData icon;
  final String title;
  final String? detail;

  /// In the locker.
  final String address;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return FeltHeading(
      title,
      icon: icon,
      detail: detail,
      trailing: FeltPill(
        label: words.invMoreShort,
        spokenLabel: words.invMore(title),
        icon: const GameIcon(GameIcons.kindPlus),
        onPressed: () =>
            AppNavigation.of(context).open(AppScreen.shop.location(address)),
      ),
    );
  }
}

class _Kind extends ConsumerWidget {
  const _Kind(this.kind);

  final LookKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final all = ref.watch(lockerProvider(kind)) ?? const [];
    final mine = [
      for (final look in all)
        if (look.isOwned) look,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        _Heading(
          icon: switch (kind) {
            LookKind.dice => GameIcons.kindDice,
            LookKind.theme => GameIcons.kindTheme,
            LookKind.frame => GameIcons.kindFrame,
            LookKind.title => GameIcons.kindTitle,
            LookKind.sound => GameIcons.kindSound,
            LookKind.stickers => GameIcons.kindStickers,
          },
          title: words.lookKind(kind),
          detail: words.invOwned('${all.length}', '${mine.length}'),
          address: kind.name,
        ),
        if (mine.isNotEmpty) LookGrid(mine),
      ],
    );
  }
}

class _Items extends ConsumerStatefulWidget {
  const _Items(this.progress);

  final Progress progress;

  @override
  ConsumerState<_Items> createState() => _ItemsState();
}

class _ItemsState extends ConsumerState<_Items> with Submitting<_Items> {
  Future<void> _use(LockerItem item) async {
    final toasts = ref.read(toastsProvider.notifier);
    final done = AppLocalizations.of(context).boostStarted;
    final store = ref.read(servicesProvider).store;
    if (await submit(() => store.useItem(item.id))) {
      toasts.show(done, ToastKind.ok);
    } else if (problem case final problem?) {
      toasts.show(problem, ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final Progress(:items, :boostGames) = widget.progress;
    final mine = [
      for (final item in LockerItem.values)
        if ((items[item.id] ?? 0) > 0) item,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        if (boostGames > 0)
          NoteStrip(icon: GameIcons.bolt, text: words.boostOn(boostGames)),
        if (mine.isEmpty)
          NavCard(
            icon: GameIcons.kindItems,
            title: words.invNoItems,
            detail: words.invNoItemsNote,
            onPressed: () =>
                AppNavigation.of(context)
                    .open(AppScreen.shop.location('items')),
          )
        else ...[
          TileGrid(
            columns: lockerColumns(context),
            children: [
              for (final item in mine)
                if (words.lockerItem(item) case (
                  final emoji,
                  final name,
                  final note,
                ))
                  LookTile(
                    key: ValueKey(item),
                    picture: EmojiPicture(emoji, count: '×${items[item.id]}'),
                    name: name,
                    note: note,
                    actions: [
                      if (item.isStartedByHand)
                        GameButton(
                          label: words.lookUse,
                          kind: GameButtonKind.gold,
                          fullWidth: true,
                          busyLabel: isBusy ? words.pleaseWait : null,
                          onPressed: () => _use(item),
                        ),
                    ],
                  ),
            ],
          ),
          FeltNote(words.invItemsNote),
        ],
      ],
    );
  }
}
