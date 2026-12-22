import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Changing the name friends see.
Future<void> showNameSheet(BuildContext context) =>
    showGameSheet(context, builder: (_) => const _NameSheet());

class _NameSheet extends ConsumerStatefulWidget {
  const _NameSheet();

  @override
  ConsumerState<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends ConsumerState<_NameSheet>
    with Submitting<_NameSheet> {
  late final _name = TextEditingController(
    text: ref.read(accountProvider)?.name,
  );

  @override
  void initState() {
    super.initState();
    // Typing replaces the old name.
    _name.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _name.text.length,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final words = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (PlayerName.check(name) case final wrong?) {
      return showProblem(words.nameProblem(wrong));
    }
    final isSaved = await submit(
      () => ref.read(servicesProvider).auth.setName(name),
    );
    if (!isSaved || !mounted) return;
    Navigator.of(context).pop();
    ref.read(toastsProvider.notifier).show(words.nameSaved, ToastKind.ok);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameSheet(
      title: words.yourName,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Lead(words.nameSheetBody),
          if (problem case final problem?) Notice(problem),
          GameField(
            label: words.yourName,
            controller: _name,
            maxLength: PlayerName.maxLength,
            autofocus: true,
            action: TextInputAction.done,
            autofill: const [AutofillHints.nickname],
            capitalization: TextCapitalization.words,
            enabled: !isBusy,
            onSubmitted: _save,
          ),
          GameButton(
            label: words.saveName,
            kind: GameButtonKind.gold,
            busyLabel: isBusy ? words.pleaseWait : null,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
