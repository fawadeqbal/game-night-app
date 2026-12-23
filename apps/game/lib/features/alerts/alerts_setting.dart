import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/alerts.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/alerts/alerts_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// On or off, and what to do where the phone doesn't let the game choose.
class AlertsSetting extends ConsumerWidget {
  const AlertsSetting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final state = ref.watch(alertsProvider);

    Future<void> turnOff() async {
      final toasts = ref.read(toastsProvider.notifier);
      await ref.read(alertsProvider.notifier).turnOff();
      toasts.show(words.alertsOff);
    }

    void choose(bool isOn) => unawaited(switch (state) {
      _ when !isOn => turnOff(),
      AlertState.needsInstall => showAlertsSheet(context),
      _ => turnOnAlerts(ref, words),
    });

    return ChoiceField(
      label: words.titleNotifications,
      value: state == AlertState.on,
      options: {true: words.on, false: words.off},
      note: switch (state) {
        AlertState.blocked => words.alertsBlockedIn(ref),
        AlertState.needsInstall => words.alertsInstall,
        _ => words.alertsNote,
      },
      onChanged: choose,
    );
  }
}
