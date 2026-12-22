import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/links.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Shows [link] as a QR code, for a friend who sits right here.
Future<void> showQrSheet(
  BuildContext context, {
  required String link,
  required String title,
  String? note,
}) => showGameSheet(
  context,
  builder: (context) {
    final words = AppLocalizations.of(context);
    return GameSheet(
      title: title,
      onClose: Navigator.of(context).pop,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.x12,
        children: [
          QrSquare(link, label: words.qrOf(title)),
          Lead(note ?? words.qrNote),
        ],
      ),
    );
  },
);

/// Opens the camera, and then whatever a friend's code leads to.
class ScanButton extends ConsumerWidget {
  const ScanButton({super.key});

  Future<void> _scan(BuildContext context, WidgetRef ref) async {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final scanner = ref.read(servicesProvider).scanner;
    switch (await scanner.scan(cancel: words.cancel)) {
      case Ok(value: null):
        return;
      case Ok(value: final text?):
        final link = Uri.tryParse(text);
        if (link == null || !InviteLink.isOurs(link)) {
          return toasts.show(words.qrOther, ToastKind.error);
        }
        navigation.open(locationFromLink(link));
      case Err():
        toasts.show(words.qrNoCamera, ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => GameButton(
    label: AppLocalizations.of(context).qrScan,
    kind: GameButtonKind.secondary,
    fullWidth: true,
    icon: const GameIcon(QrSquare.icon),
    onPressed: () => unawaited(_scan(context, ref)),
  );
}
