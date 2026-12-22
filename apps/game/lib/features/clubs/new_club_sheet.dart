import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/clubs/club_copies.dart';
import 'package:game_night/features/clubs/club_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// A name, a tag and an emblem, and there is a club.
Future<void> showNewClubSheet(BuildContext context) =>
    showGameSheet(context, builder: (_) => const _NewClub());

class _NewClub extends ConsumerStatefulWidget {
  const _NewClub();

  @override
  ConsumerState<_NewClub> createState() => _NewClubState();
}

class _NewClubState extends ConsumerState<_NewClub> with Submitting {
  final _name = TextEditingController();
  final _tag = TextEditingController();
  var _emblem = ClubEmblem.shield;

  static final _notInTag = RegExp('[^A-Za-z0-9]');

  @override
  void dispose() {
    _name.dispose();
    _tag.dispose();
    super.dispose();
  }

  bool get _isReady =>
      _name.text.trim().length >= 2 && _tag.text.trim().length >= 2;

  Future<void> _create() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final navigator = Navigator.of(context);
    final clubs = ref.read(servicesProvider).clubs;
    final isMade = await submit(
      () => changeClub(
        clubs,
        () => clubs.create(
          name: _name.text.trim(),
          tag: _tag.text.trim().toUpperCase(),
          emblem: _emblem,
        ),
      ),
    );
    if (!isMade) return;
    toasts.show(words.clubReady, ToastKind.ok);
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameSheet(
      title: words.clubStart,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          GameField(
            label: words.clubName,
            hint: words.clubNameHint,
            controller: _name,
            maxLength: 24,
            autofocus: true,
            action: TextInputAction.next,
            capitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
          ),
          GameField(
            label: words.clubTagLabel,
            hint: words.clubTagHint,
            controller: _tag,
            maxLength: 4,
            action: TextInputAction.done,
            capitalization: TextCapitalization.characters,
            formatters: [
              FilteringTextInputFormatter.deny(_notInTag),
              TextInputFormatter.withFunction(
                (_, now) => now.copyWith(text: now.text.toUpperCase()),
              ),
            ],
            onChanged: (_) => setState(() {}),
          ),
          LabeledField(
            label: words.clubEmblem,
            child: EmblemChoice(
              options: {
                for (final emblem in ClubEmblem.values)
                  emblem: (emblem.art, words.emblemName(emblem)),
              },
              value: _emblem,
              onChanged: (emblem) => setState(() => _emblem = emblem),
            ),
          ),
          if (problem case final problem?) Notice(problem),
          GameButton(
            label: words.clubCreate,
            kind: GameButtonKind.gold,
            busyLabel: isBusy ? words.cupCreating : null,
            onPressed: _isReady ? () => unawaited(_create()) : null,
          ),
        ],
      ),
    );
  }
}
