import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/profile/photo_sheet.dart';
import 'package:game_night/features/profile/profile_copies.dart';
import 'package:game_night/features/profile/profile_parts.dart';
import 'package:game_night/features/ranked/ranked_copies.dart';
import 'package:game_night/features/settings/name_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// The player's own profile.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final account = ref.watch(accountProvider);
    final id = account?.id ?? '';
    final profile = playerProvider(id);
    final isGuest = account?.isGuest ?? false;
    return GamePage(
      title: words.titleProfile,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      actions: [
        FeltButton(
          label: words.settings,
          icon: const GameIcon(GameIcons.menuGear),
          showLabel: false,
          onPressed: () => navigation.open(AppScreen.settings.path),
        ),
      ],
      onRefresh: () => Future.wait<void>([
        refreshAll(ref, also: [playerLookProvider(id), pastGamesProvider(id)]),
        ref.read(profile.notifier).refresh(),
        ref.read(playerStandingProvider(id).notifier).refresh(),
      ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          _Head(id: id, name: account?.name ?? ''),
          if (isGuest) const _SaveIt(),
          const _Shortcuts(),
          CopyArea(
            profile,
            icon: GameIcons.menuUser,
            builder: (player) => player == null
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Space.x14,
                    children: [
                      ProfileStats(
                        player,
                        ranked: isGuest
                            ? null
                            : ref.watch(rankedProvider).value?.points,
                        onRanked: () => navigation.open(AppScreen.ranked.path),
                      ),
                      TrophyCabinet(player),
                      BadgeShelf(player),
                      ProfileRecords(player),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// It shows before anything is asked: the phone knows all of it.
class _Head extends ConsumerWidget {
  const _Head({required this.id, required this.name});

  final String id;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final progress = ref.watch(progressProvider).value?.value;
    final into = progress?.intoLevel ?? 0;
    return ProfileHead(
      avatar: GameAvatar(
        name: name,
        color: GameAvatar.colors.first,
        size: ProfileHead.avatarSize,
        ring: ProfileHead.ring,
        image: ref.watch(myPhotoProvider),
      ),
      name: name,
      tags: profileTags(context, ref, id, level: progress?.level ?? 1),
      onPhoto: (
        label: words.photoChange,
        onPressed: () => unawaited(changePhoto(context, ref)),
      ),
      onName: (
        label: words.changeName,
        onPressed: () => unawaited(showNameSheet(context)),
      ),
      wealth: profileWealth(
        context,
        ref,
        id,
        balance: progress?.balance,
        onPressed: () => AppNavigation.of(context).open(AppScreen.wallet.path),
      ),
      children: [
        if (progress != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.x4,
            children: [
              XpBar.onCard(progress: into / 100),
              SmallNote(
                words.xpToLevel('${progress.level + 1}', '${100 - into}'),
              ),
            ],
          ),
      ],
    );
  }
}

/// Guests lose all of it with the phone.
class _SaveIt extends StatelessWidget {
  const _SaveIt();

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Lead(words.guestAccount),
          GameButton(
            label: words.saveProgress,
            kind: GameButtonKind.gold,
            onPressed: () =>
                AppNavigation.of(context).open(AppScreen.save.path),
          ),
        ],
      ),
    );
  }
}

/// The player's things.
class _Shortcuts extends ConsumerWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final coins = ref.watch(progressProvider).value?.value.balance.coins;
    void open(AppScreen screen, [String? tab]) =>
        AppNavigation.of(context).open(screen.location(tab));
    return TileGrid(
      columns: isLargeText(context) ? 2 : 4,
      children: [
        ShortcutTile(
          icon: const CoinIcon(size: 26),
          title: coins == null ? '–' : formatShort(coins),
          detail: words.titleWallet,
          onPressed: () => open(AppScreen.wallet),
        ),
        ShortcutTile(
          icon: const GameIcon(GameIcons.menuBag),
          title: words.titleShop,
          detail: words.shortShopNote,
          onPressed: () => open(AppScreen.shop),
        ),
        ShortcutTile(
          icon: const GameIcon(GameIcons.locker),
          title: words.titleInventory,
          detail: words.shortInventoryNote,
          onPressed: () => open(AppScreen.inventory),
        ),
        ShortcutTile(
          icon: const GameIcon(GameIcons.gift),
          title: words.shortDaily,
          detail: words.shortDailyNote,
          onPressed: () => open(AppScreen.activities, 'daily'),
        ),
      ],
    );
  }
}
