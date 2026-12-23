import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/alerts.dart';
import 'package:game_night/features/alerts/alerts_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// The same offer at the top of the inbox, for whoever opens the bell.
class AlertsCard extends ConsumerWidget {
  const AlertsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(alertsProvider);
    final words = AppLocalizations.of(context);
    final canTurnOn = state == AlertState.off;
    return NewsCard(
      title: switch (state) {
        AlertState.needsInstall => words.alertsInstallTitle,
        _ => words.alertsNeverMiss,
      },
      body: switch (state) {
        AlertState.needsInstall => words.alertsInstall,
        AlertState.blocked => words.alertsBlockedIn(ref),
        _ => words.alertsCard,
      },
      action: canTurnOn ? words.alertsTurnOnShort : null,
      onAction: canTurnOn ? () => unawaited(turnOnAlerts(ref, words)) : null,
      hideLabel: words.hideThis,
      onHide: ref.read(alertsProvider.notifier).hideCard,
    );
  }
}
