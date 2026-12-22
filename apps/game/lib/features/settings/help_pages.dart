import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Opens [page] in the browser, or says where it is on a phone without one.
Future<void> openHelpPage(WidgetRef ref, HelpPage page) async {
  final words = AppLocalizations.of(ref.context);
  final toasts = ref.read(toastsProvider.notifier);
  if (await ref.read(servicesProvider).sharing.page(page.address)) return;
  final Uri(:host, :path) = page.address;
  toasts.show(words.legalNoBrowser('$host$path'), ToastKind.error);
}
