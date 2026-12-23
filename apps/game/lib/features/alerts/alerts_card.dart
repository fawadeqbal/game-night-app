import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/alerts.dart';
import 'package:game_night/features/alerts/alerts_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// The same offer at the top of the inbox, for whoever opens the bell.
class AlertsCard extends ConsumerStatefulWidget {
  const AlertsCard({super.key});

  @override
  ConsumerState<AlertsCard> createState() => _AlertsCardState();
}

class _AlertsCardState extends ConsumerState<AlertsCard> {
  bool _isBusy = false;

  Future<void> _turnOn() async {
    setState(() => _isBusy = true);
    await turnOnAlerts(ref, AppLocalizations.of(context));
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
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
      action: switch (canTurnOn) {
        true when _isBusy => words.alertsTurningOn,
        true => words.alertsTurnOnShort,
        false => null,
      },
      onAction: canTurnOn && !_isBusy ? () => unawaited(_turnOn()) : null,
      hideLabel: words.hideThis,
      onHide: ref.read(alertsProvider.notifier).hideCard,
    );
  }
}
