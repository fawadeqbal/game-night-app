import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/settings/help_pages.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// What deleting the account means, and the button that does it.
Future<void> showDeleteAccountSheet(BuildContext context) =>
    showGameSheet(context, builder: (_) => const _DeleteAccount());

class _DeleteAccount extends ConsumerStatefulWidget {
  const _DeleteAccount();

  @override
  ConsumerState<_DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends ConsumerState<_DeleteAccount>
    with Submitting<_DeleteAccount> {
  Future<void> _delete() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final photo = ref.read(profileProvider).value?.photo;
    final isDeleted = await submit(
      () => ref.read(servicesProvider).auth.deleteAccount(photo: photo),
    );
    if (!isDeleted) return;
    toasts.show(words.accountDeleteDone, ToastKind.ok);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameSheet(
      title: words.accountDeleteTitle,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          Lead(words.accountDeleteGoes),
          Lead(words.accountDeleteStays),
          if (problem case final problem?) Notice(problem),
          ConfirmButton(
            label: words.accountDeleteForever,
            confirmLabel: words.accountDeleteTap,
            kind: GameButtonKind.danger,
            busyLabel: isBusy ? words.pleaseWait : null,
            onConfirmed: () => unawaited(_delete()),
          ),
          Center(
            child: LinkButton(
              words.accountDeleteAsk,
              isSmall: true,
              onPressed: () =>
                  unawaited(openHelpPage(ref, HelpPage.deleteAccount)),
            ),
          ),
        ],
      ),
    );
  }
}
