import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/alerts.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Offers notifications at a moment they are worth something: after a game, or
/// on joining a tournament. Does nothing if they were offered lately, are on,
/// or something else is over the screen.
void offerAlerts(NavigatorState navigator, {bool isForMatch = false}) {
  if (!navigator.mounted) return;
  Route<void>? top;
  navigator.popUntil((route) {
    top = route;
    return true;
  });
  if (top?.settings is! Page) return;
  final app = ProviderScope.containerOf(navigator.context, listen: false);
  if (!app.read(alertsProvider.notifier).takeOffer()) return;
  unawaited(showAlertsSheet(navigator.context, isForMatch: isForMatch));
}

extension AlertWords on AppLocalizations {
  /// Where to allow them again.
  String alertsBlockedIn(WidgetRef ref) =>
      ref.read(servicesProvider).isInBrowser
      ? alertsBlocked
      : alertsBlockedPhone;
}

Future<void> showAlertsSheet(BuildContext context, {bool isForMatch = false}) =>
    showGameSheet(context, builder: (_) => _AlertsSheet(isForMatch));

/// Turns them on straight from a tap and says how that went.
Future<void> turnOnAlerts(WidgetRef ref, AppLocalizations words) async {
  final toasts = ref.read(toastsProvider.notifier);
  final app = ProviderScope.containerOf(ref.context, listen: false);
  final blocked = words.alertsBlockedIn(ref);
  final isInBrowser = ref.read(servicesProvider).isInBrowser;
  final result = await app.read(alertsProvider.notifier).turnOn();
  switch (result) {
    case Err(failure: UnexpectedFailure(:final message)):
      final text = isInBrowser
          ? words.alertsFailedBrowser(message)
          : words.alertsFailedPhone(message);
      return toasts.show(text, ToastKind.error);
    case Err(:final failure):
      return toasts.showFailure(failure);
    case Ok():
  }
  switch (app.read(alertsProvider)) {
    case AlertState.on:
      toasts.show(words.alertsOn, ToastKind.ok);
    case AlertState.blocked:
      toasts.show(blocked);
    case _:
      toasts.show(words.alertsStayOff);
  }
}

class _AlertsSheet extends ConsumerStatefulWidget {
  const _AlertsSheet(this.isForMatch);

  final bool isForMatch;

  @override
  ConsumerState<_AlertsSheet> createState() => _AlertsSheetState();
}

class _AlertsSheetState extends ConsumerState<_AlertsSheet> {
  bool _isBusy = false;

  Future<void> _turnOn() async {
    setState(() => _isBusy = true);
    await turnOnAlerts(ref, AppLocalizations.of(context));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    void close() => Navigator.of(context).pop();
    if (ref.watch(alertsProvider) == AlertState.needsInstall) {
      return GameSheet(
        title: words.alertsInstallTitle,
        onClose: close,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Lead(words.alertsInstall),
            GameButton(
              label: words.alertsGotIt,
              kind: GameButtonKind.gold,
              onPressed: close,
            ),
          ],
        ),
      );
    }
    return GameSheet(
      title: widget.isForMatch ? words.alertsMatchReady : words.alertsNeverMiss,
      onClose: close,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          Lead(words.alertsLead),
          PerkList([words.alertsTurn, words.alertsInvite, words.alertsMatch]),
          const SizedBox(height: Space.x4),
          GameButton(
            label: words.alertsTurnOn,
            kind: GameButtonKind.gold,
            busyLabel: _isBusy ? words.alertsTurningOn : null,
            onPressed: () => unawaited(_turnOn()),
          ),
          GameButton(
            label: words.notNow,
            kind: GameButtonKind.secondary,
            onPressed: close,
          ),
          SmallNote(words.alertsLater, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
