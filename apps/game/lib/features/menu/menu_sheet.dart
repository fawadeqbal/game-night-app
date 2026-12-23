import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/connection.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/looks.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/home/join_sheet.dart';
import 'package:game_night/features/menu/menu_places.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Every place in the game, in groups.
Future<void> showMenuSheet(BuildContext context) =>
    showGameSheet(context, builder: (_) => const _MenuSheet());

class _MenuSheet extends ConsumerWidget {
  const _MenuSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final waiting = ref.watch(waitingProvider);
    final config = ref.watch(configProvider);
    final isGuest =
        ref.watch(accountProvider.select((account) => account?.isGuest)) ??
        false;

    MenuItem item(MenuHue hue, MenuPlace place) => MenuItem(
      hue: hue,
      icon: place.icon,
      label: place.label,
      count: waiting.on(place.screen),
      isLocked: isGuest && place.screen.gate != null,
      onPressed: () => place.screen == AppScreen.join
          ? _join(context)
          : AppNavigation.of(context).open(place.screen.path),
    );

    return GameSheet(
      isMenu: true,
      title: words.menu,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x16,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: Space.x6),
            child: _Player(),
          ),
          if (!ref.watch(isOnlineProvider))
            AsOfNote(ref.watch(progressProvider).value),
          for (final group in menuGroups(
            words,
            isInBrowser: ref.watch(servicesProvider).isInBrowser,
          ))
            MenuGroup(
              title: group.title,
              hue: group.hue,
              items: [
                for (final place in group.places)
                  if (config.has(place.screen.feature ?? ''))
                    item(group.hue, place),
              ],
            ),
          const _Switches(),
        ],
      ),
    );
  }

  /// The join sheet takes the menu's place.
  void _join(BuildContext context) {
    final navigator = Navigator.of(context)..pop();
    unawaited(showJoinSheet(navigator.context));
  }
}

class _Player extends ConsumerWidget {
  const _Player();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final name = ref.watch(accountProvider.select((a) => a?.name)) ?? '';
    final progress = ref.watch(progressProvider).value?.value;
    final level = progress == null ? null : words.levelShort(progress.level);
    final money = progress?.balance;
    return MenuPlayer(
      name: name,
      label: [
        name,
        ?level,
        if (money != null) words.walletHas(money.coins, money.gems),
      ].join(', '),
      levelLabel: level,
      progress: (progress?.intoLevel ?? 0) / 100,
      image: ref.watch(myPhotoProvider),
      frame: ref.watch(myFrameProvider),
      coins: money?.coins,
      gems: money?.gems,
      onPressed: () => AppNavigation.of(context).open(AppScreen.profile.path),
    );
  }
}

/// Light or dark, and sound, without leaving the menu.
class _Switches extends ConsumerWidget {
  const _Switches();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasSound = ref.watch(soundProvider);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: GameColors.of(context).line)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: Space.x14),
        child: Row(
          spacing: Space.x8,
          children: [
            Expanded(
              child: MenuSwitch(
                icon: isDark ? GameIcons.menuMoon : GameIcons.menuSun,
                label: isDark ? words.lightMode : words.darkMode,
                isOn: isDark,
                onPressed: () => ref
                    .read(modeProvider.notifier)
                    .choose(isDark ? ThemeMode.light : ThemeMode.dark),
              ),
            ),
            Expanded(
              child: MenuSwitch(
                icon: hasSound ? GameIcons.spk : GameIcons.spkoff,
                label: hasSound ? words.soundOn : words.soundOff,
                isOn: hasSound,
                onPressed: () =>
                    ref.read(soundProvider.notifier).choose(isOn: !hasSound),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
