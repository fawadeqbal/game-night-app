import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/alerts.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/graphics.dart';
import 'package:game_night/app/looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/alerts/alerts_setting.dart';
import 'package:game_night/features/bump/bump.dart';
import 'package:game_night/features/safety/silenced_sheet.dart';
import 'package:game_night/features/settings/account_card.dart';
import 'package:game_night/features/settings/help_pages.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Everything the player can set. Each choice shows and is kept at once.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGuest =
        ref.watch(accountProvider.select((account) => account?.isGuest)) ??
        true;
    final words = AppLocalizations.of(context);
    return GamePage(
      title: words.settings,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      child: LongColumn.page(
        spacing: Space.x14,
        children: [
          const AccountCard(),
          const _Appearance(),
          const _SoundAndFeel(),
          if (ref.watch(alertsProvider) != AlertState.missing)
            _Section(words.titleNotifications, const [AlertsSetting()]),
          const _FairPlay(),
          const _Players(),
          if (!isGuest) const _Watching(),
          const _Legal(),
        ],
      ),
    );
  }
}

/// A card with its title and settings, evenly apart.
class _Section extends StatelessWidget {
  const _Section(this.title, this.children, {this.gap = Space.x10});

  final String title;
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => GameCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title),
        for (final (at, child) in children.indexed) ...[
          if (at > 0) SizedBox(height: gap),
          child,
        ],
      ],
    ),
  );
}

class _Appearance extends ConsumerWidget {
  const _Appearance();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return _Section(words.appearance, gap: 0, [
      ChoiceField(
        label: words.lightOrDark,
        value: ref.watch(modeProvider),
        options: {
          ThemeMode.system: words.asPhone,
          ThemeMode.light: words.light,
          ThemeMode.dark: words.dark,
        },
        onChanged: ref.read(modeProvider.notifier).choose,
      ),
      const SizedBox(height: Space.x10),
      LogoColorField(
        label: words.logoColor,
        value: ref.watch(logoColorProvider),
        names: {
          for (final color in LogoColor.values)
            color: words.logoColorName(color),
        },
        note: words.logoColorNote,
        onChanged: ref.read(logoColorProvider.notifier).choose,
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: LinkButton(
          words.changeBoard,
          isSmall: true,
          onPressed: () =>
              AppNavigation.of(context).open(AppScreen.shop.location('theme')),
        ),
      ),
    ]);
  }
}

class _SoundAndFeel extends ConsumerWidget {
  const _SoundAndFeel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    Widget onOff(
      String label,
      NotifierProvider<SwitchNotifier, bool> setting, {
      void Function({required bool isOn})? choose,
    }) => ChoiceField(
      label: label,
      value: ref.watch(setting),
      options: {true: words.on, false: words.off},
      onChanged: (isOn) =>
          (choose ?? ref.read(setting.notifier).choose)(isOn: isOn),
    );
    return _Section(words.soundAndFeel, [
      onOff(
        words.sound,
        soundProvider,
        choose: ({required isOn}) => chooseSound(ref, isOn: isOn),
      ),
      ChoiceField(
        label: words.soundPack,
        value: ref.watch(soundPackProvider),
        options: {
          SoundPack.classic: words.packClassic,
          SoundPack.stadium: words.packStadium,
          SoundPack.quiet: words.packQuiet,
        },
        note: words.packNote,
        onChanged: (pack) => chooseSoundPack(ref, pack),
      ),
      onOff(
        words.vibration,
        vibrationProvider,
        choose: ({required isOn}) => chooseVibration(ref, isOn: isOn),
      ),
      onOff(words.tapSound, tapSoundProvider),
      const _Graphics(),
      ChoiceField(
        label: words.language,
        value: Localizations.localeOf(context).languageCode,
        // Each in its own language, so it can be found again.
        options: const {'en': 'English', 'ur': 'اردو'},
        onChanged: (code) =>
            ref.read(languageProvider.notifier).choose(Locale(code)),
      ),
      GameButton(
        label: words.openLocker,
        kind: GameButtonKind.soft,
        onPressed: () =>
            AppNavigation.of(context).open(AppScreen.shop.location('sound')),
      ),
    ]);
  }
}

class _Graphics extends ConsumerWidget {
  const _Graphics();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final choice = ref.watch(graphicsChoiceProvider);
    final isLowered =
        choice == GraphicsChoice.auto && ref.watch(isLightProvider);
    return ChoiceField(
      label: words.graphics,
      value: choice,
      options: {
        GraphicsChoice.auto: words.graphicsAuto,
        GraphicsChoice.smooth: words.graphicsSmooth,
        GraphicsChoice.full: words.graphicsFull,
      },
      note: isLowered ? words.graphicsLowered : words.graphicsNote,
      onChanged: ref.read(graphicsChoiceProvider.notifier).choose,
    );
  }
}

class _FairPlay extends StatelessWidget {
  const _FairPlay();

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return _Section(words.fairPlay, [
      GameButton(
        label: words.fairCheck,
        kind: GameButtonKind.soft,
        icon: const GameIcon(GameIcons.menuDice),
        onPressed: () => AppNavigation.of(context).open(AppScreen.fair.path),
      ),
    ]);
  }
}

class _Players extends ConsumerWidget {
  const _Players();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final canBump = switch (ref.watch(bumpAccessProvider).value) {
      null || NearbyAccess.missing => false,
      _ => true,
    };
    return _Section(words.players, [
      if (canBump)
        ChoiceField(
          label: words.bumpTitle,
          value: ref.watch(bumpOnProvider),
          options: {true: words.on, false: words.off},
          note: words.bumpPrivacy,
          onChanged: (isOn) => unawaited(chooseBump(ref, isOn: isOn)),
        ),
      GameButton(
        label: words.safetyList,
        kind: GameButtonKind.soft,
        onPressed: () => unawaited(showSilencedSheet(context)),
      ),
    ]);
  }
}

class _Legal extends ConsumerWidget {
  const _Legal();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return _Section(words.legalTitle, [
      GameButton(
        label: words.supportWrite,
        kind: GameButtonKind.soft,
        icon: const GameIcon(GameIcons.chat),
        onPressed: () => AppNavigation.of(context).open(AppScreen.support.path),
      ),
      for (final (label, page) in [
        (words.legalPrivacy, HelpPage.privacy),
        (words.legalTerms, HelpPage.terms),
      ])
        GameButton(
          label: label,
          kind: GameButtonKind.soft,
          onPressed: () => unawaited(openHelpPage(ref, page)),
        ),
    ]);
  }
}

final _canWatchProvider = StreamProvider<bool?>((ref) {
  ref.watch(accountProvider.select((account) => account?.id));
  return ref
      .watch(servicesProvider)
      .profile
      .friendsCanWatch()
      .watch()
      .map((copy) => copy?.value);
});

class _Watching extends ConsumerWidget {
  const _Watching();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return _Section(words.watching, [
      ChoiceField(
        label: words.canWatch,
        value: ref.watch(_canWatchProvider).value,
        options: {true: words.on, false: words.off},
        note: words.canWatchNote,
        onChanged: (allowed) => ref
            .read(servicesProvider)
            .profile
            .setFriendsCanWatch(allowed: allowed),
      ),
    ]);
  }
}
