import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/daily/daily_card.dart';
import 'package:game_night/features/home/home_friends.dart';
import 'package:game_night/features/home/home_news.dart';
import 'package:game_night/features/home/join_sheet.dart';
import 'package:game_night/features/home/ongoing_cards.dart';
import 'package:game_night/features/menu/menu_sheet.dart';
import 'package:game_night/features/tournaments/champion_news.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Where everything starts. It fits one screen, with the dice taking what is
/// left, and scrolls only when large text needs the room.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const double _maxWidth = 560;
  static const double _maxWidthWide = 980;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screen = MediaQuery.sizeOf(context);
    // A phone on its side: the dice beside the buttons.
    final isWide =
        screen.width > screen.height &&
        screen.height <= Breakpoints.shortLandscape;
    return Scaffold(
      body: ChampionGate(
        child: PageBackdrop(
          child: Column(
            children: [
              const RepaintBoundary(child: _TopRow()),
              Expanded(
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(
                    left: Space.x16,
                    right: Space.x16,
                    bottom: Space.x10,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isWide ? _maxWidthWide : _maxWidth,
                      ),
                      child: PageArrival(
                        child: isWide ? const _WideBody() : const _TallBody(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TallBody extends ConsumerWidget {
  const _TallBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) => PullToRefresh(
    onRefresh: () => refreshAll(ref),
    sliver: const SliverFillRemaining(
      hasScrollBody: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            // Alone in a stack, it takes no room of its own.
            child: Stack(children: [Positioned.fill(child: _Scene())]),
          ),
          _Sections(),
        ],
      ),
    ),
  );
}

class _WideBody extends ConsumerWidget {
  const _WideBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    spacing: Space.x16,
    children: [
      const Expanded(flex: 4, child: _Scene()),
      Expanded(
        flex: 5,
        child: PullToRefresh(
          onRefresh: () => refreshAll(ref),
          sliver: const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: _Sections()),
          ),
        ),
      ),
    ],
  );
}

class _Scene extends ConsumerWidget {
  const _Scene();

  @override
  Widget build(BuildContext context, WidgetRef ref) => HomeScene(
    diceLabel: AppLocalizations.of(context).rollForFun,
    onRoll: () => ref.read(cueProvider)(Cue.roll),
  );
}

class _TopRow extends ConsumerWidget {
  const _TopRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    void open(AppScreen screen) => AppNavigation.of(context).open(screen.path);
    final name = ref.watch(accountProvider.select((a) => a?.name)) ?? '';
    final progress = ref.watch(progressProvider).value?.value;
    final unread = ref.watch(waitingProvider.select((w) => w.unread));
    final inMenu = ref.watch(waitingInMenuProvider);
    return HomeTopRow(
      player: PlayerChip(
        name: name,
        levelLabel: progress == null ? null : words.levelShort(progress.level),
        progress: (progress?.intoLevel ?? 0) / 100,
        image: ref.watch(myPhotoProvider),
        frame: ref.watch(myFrameProvider),
        onPressed: () => open(AppScreen.profile),
      ),
      wallet: progress == null
          ? null
          : WalletButton(
              coins: progress.balance.coins,
              gems: progress.balance.gems,
              label: words.walletHas(
                progress.balance.coins,
                progress.balance.gems,
              ),
              onPressed: () => open(AppScreen.wallet),
            ),
      bell: BellButton(
        label: words.bellLabel(unread),
        count: unread,
        onPressed: () => open(AppScreen.notifications),
      ),
      menu: MenuButton(
        label: words.menuLabel(inMenu),
        count: inMenu,
        onPressed: () => unawaited(showMenuSheet(context)),
      ),
    );
  }
}

/// Everything under the dice.
class _Sections extends StatelessWidget {
  const _Sections();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final section in const [
        HomeDailyShot(),
        HomeNews(),
        _LiveNumbers(),
        OngoingCards(),
        _PlayButtons(),
        _Invite(),
        HomeFriends(),
        _Dock(),
      ])
        // A tap on one draws only that one.
        RepaintBoundary(
          child: GapAbove(HomeMetrics.of(context).gap, child: section),
        ),
    ],
  );
}

class _LiveNumbers extends ConsumerWidget {
  const _LiveNumbers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final now = ref.watch(liveNowProvider(null));
    String number(int? n) => n == null ? '–' : formatShort(n);
    return LiveStrip(
      label: words.titleOpenRooms,
      isLive: now != null,
      numbers: [
        (value: number(now?.online), label: words.liveOnline),
        (value: number(now?.playing), label: words.liveInGames),
        if (ref.watch(configProvider).has(AppScreen.openRooms.feature!))
          (value: number(now?.openRooms), label: words.liveOpenRooms),
      ],
      roomsLabel: words.rooms,
      onPressed: () => AppNavigation.of(context).open(AppScreen.openRooms.path),
    );
  }
}

class _PlayButtons extends ConsumerWidget {
  const _PlayButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final metrics = HomeMetrics.of(context);
    final isGuest = ref.watch(accountProvider.select((a) => a?.isGuest));
    final invites = ref.watch(
      waitingProvider.select((waiting) => waiting.tournamentInvites),
    );
    void open(AppScreen screen) => AppNavigation.of(context).open(screen.path);

    Widget button(
      BigButtonKind kind,
      String title,
      GameIconData icon,
      VoidCallback onPressed, {
      bool needsAccount = false,
      int count = 0,
    }) => Expanded(
      child: BigButton(
        kind: kind,
        title: title,
        icon: GameIcon(icon),
        size: metrics.button,
        centered: true,
        isLocked: needsAccount && (isGuest ?? false),
        badge: count == 0 ? null : CountBadge(count: count, size: 20),
        onPressed: onPressed,
      ),
    );
    Widget pair(Widget first, Widget second) =>
        Row(spacing: metrics.gap, children: [first, second]);

    // The biggest button is one that works: a guest can't play for coins yet.
    final quick = (words.titleQuick, GameIcons.bolt, AppScreen.quick);
    final (big, small) = isGuest ?? false
        ? ((words.play, GameIcons.play, AppScreen.play), quick)
        : (quick, (words.createRoom, GameIcons.kindPlus, AppScreen.play));

    return Column(
      spacing: metrics.gap,
      children: [
        BigButton(
          kind: BigButtonKind.play,
          title: big.$1,
          icon: GameIcon(big.$2),
          size: metrics.play,
          centered: true,
          onPressed: () => open(big.$3),
        ),
        pair(
          button(
            BigButtonKind.quick,
            small.$1,
            small.$2,
            () => open(small.$3),
            needsAccount: small.$3.gate != null,
          ),
          button(
            BigButtonKind.ranked,
            words.titleRanked,
            GameIcons.medal,
            () => open(AppScreen.ranked),
            needsAccount: true,
          ),
        ),
        pair(
          button(
            BigButtonKind.join,
            words.join,
            GameIcons.join,
            () => unawaited(showJoinSheet(context)),
          ),
          button(
            BigButtonKind.cup,
            words.titleTournament,
            GameIcons.cup,
            () => open(AppScreen.tournaments),
            needsAccount: true,
            count: invites,
          ),
        ),
        pair(
          button(
            BigButtonKind.cpu,
            words.titleCpu,
            GameIcons.bot,
            () => open(AppScreen.cpu),
          ),
          button(
            BigButtonKind.off,
            words.offline,
            GameIcons.table,
            () => open(AppScreen.offline),
          ),
        ),
      ],
    );
  }
}

class _Invite extends ConsumerWidget {
  const _Invite();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(configProvider).has(AppScreen.invite.feature!)) {
      return const SizedBox.shrink();
    }
    final words = AppLocalizations.of(context);
    return InviteBanner(
      title: words.inviteBoth,
      action: words.inviteVerb,
      onPressed: () => AppNavigation.of(context).open(AppScreen.invite.path),
    );
  }
}

class _Dock extends ConsumerWidget {
  const _Dock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final metrics = HomeMetrics.of(context);
    final waiting = ref.watch(waitingProvider);
    final mint = DockColors.of(context).mint;

    Widget tile(
      AppScreen screen,
      String label,
      GameIconData icon,
      Color color,
    ) => MenuTile(
      icon: GameIcon(icon),
      iconColor: color,
      label: label,
      dock: true,
      size: metrics.dock,
      badge: switch (waiting.on(screen)) {
        0 => null,
        final count => CountBadge(count: count, size: 18, hasRing: true),
      },
      onPressed: () => AppNavigation.of(context).open(screen.path),
    );

    return TileGrid(
      gap: metrics.gap,
      children: [
        tile(
          AppScreen.store,
          words.titleShop,
          GameIcons.ecoicCart,
          GameColors.gold,
        ),
        tile(
          AppScreen.activities,
          words.titleActivities,
          GameIcons.ecoicGoals,
          mint,
        ),
        tile(
          AppScreen.stash,
          words.titleStash,
          GameIcons.ecoicChest,
          DockColors.of(context).chest,
        ),
      ],
    );
  }
}
