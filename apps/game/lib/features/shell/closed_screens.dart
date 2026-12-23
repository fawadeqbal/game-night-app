import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/auth/perks.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/screen_names.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Something only saved players can do, and what else saving brings.
class GuestGateScreen extends StatelessWidget {
  const GuestGateScreen(this.screen, this.gate, {super.key});

  final AppScreen screen;
  final GuestGate gate;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return ClosedScreen(
      bar: words.screenName(screen),
      icon: const GameIcon(GameIcons.star, size: 44, color: GameColors.gold),
      title: words.gateTitle(gate),
      body: words.gateBody,
      list: PerkList(words.savedPerks),
      buttons: [
        GameButton(
          label: words.createAccount,
          kind: GameButtonKind.gold,
          onPressed: () => AppNavigation.of(context).open(AppScreen.save.path),
        ),
        GameButton(
          label: words.notNow,
          kind: GameButtonKind.secondary,
          fullWidth: true,
          onPressed: AppNavigation.of(context).home,
        ),
      ],
    );
  }
}

/// Something that needs a connection, opened without one, and the games that
/// don't. The screen opens by itself once the phone is back online.
class NeedsOnlineScreen extends ConsumerWidget {
  const NeedsOnlineScreen(this.screen, {super.key});

  final AppScreen screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    void open(AppScreen screen) => AppNavigation.of(context).open(screen.path);
    return ClosedScreen(
      bar: words.screenName(screen),
      title: words.needsOnline(words.screenName(screen)),
      body: words.needsOnlineBody,
      buttons: [
        GameButton(
          label: words.titleCpu,
          kind: GameButtonKind.gold,
          onPressed: () => open(AppScreen.cpu),
        ),
        GameButton(
          label: words.passThePhone,
          kind: GameButtonKind.secondary,
          fullWidth: true,
          onPressed: () => open(AppScreen.offline),
        ),
        if (!ref.watch(servicesProvider).isInBrowser)
          GameButton(
            label: words.titleNearby,
            kind: GameButtonKind.secondary,
            fullWidth: true,
            onPressed: () => open(AppScreen.nearby),
          ),
      ],
    );
  }
}

/// A feature the team switched off for a while.
class FeatureOffScreen extends StatelessWidget {
  const FeatureOffScreen(this.screen, {super.key});

  final AppScreen screen;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final name = words.screenName(screen);
    return ClosedScreen(
      bar: name,
      title: words.featureOff(name),
      body: words.featureOffBody,
      buttons: [_GoHome(words.goHome)],
    );
  }
}

/// A screen that a later version of the app brings.
class NotReadyScreen extends StatelessWidget {
  const NotReadyScreen(this.screen, {super.key});

  final AppScreen screen;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return ClosedScreen(
      bar: words.screenName(screen),
      title: words.notReady,
      body: words.notReadyBody,
      buttons: [_GoHome(words.goHome)],
    );
  }
}

class _GoHome extends StatelessWidget {
  const _GoHome(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => GameButton(
    label: label,
    kind: GameButtonKind.gold,
    onPressed: AppNavigation.of(context).home,
  );
}

/// One card in the middle that says why there is nothing here, and what to do
/// instead.
class ClosedScreen extends StatelessWidget {
  const ClosedScreen({
    required this.bar,
    required this.title,
    required this.body,
    required this.buttons,
    this.icon,
    this.list,
    super.key,
  });

  final String bar;
  final Widget? icon;
  final String title;
  final String body;
  final Widget? list;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => GamePage(
    title: bar,
    onBack: AppNavigation.of(context).back,
    centered: true,
    maxWidth: GamePage.mid,
    child: GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (icon case final icon?) Center(child: icon),
          CardTitle(title, textAlign: TextAlign.center),
          Lead(body, textAlign: TextAlign.center),
          ?list,
          const SizedBox(height: Space.x16),
          for (final (index, button) in buttons.indexed) ...[
            if (index > 0) const SizedBox(height: Space.x10),
            button,
          ],
        ],
      ),
    ),
  );
}
