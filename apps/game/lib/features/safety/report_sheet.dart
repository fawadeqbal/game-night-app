import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Telling the team about a player. The [roomCode] is where it happened.
Future<void> showReportSheet(
  BuildContext context, {
  required String userId,
  required String name,
  String? roomCode,
}) => showGameSheet(
  context,
  builder: (_) => _ReportSheet(userId, name, roomCode),
);

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet(this.userId, this.name, this.roomCode);

  final String userId;
  final String name;
  final String? roomCode;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet>
    with Submitting<_ReportSheet> {
  static const _longest = 300;

  final _note = TextEditingController();
  ReportReason? _reason;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send(ReportReason reason) async {
    final words = AppLocalizations.of(context);
    final note = _note.text.trim();
    // Someone reported twice in a day is told the same: it has arrived.
    final isSent = await submit(
      () => ref
          .read(servicesProvider)
          .profile
          .report(
            widget.userId,
            reason,
            note: note.isEmpty ? null : note,
            roomCode: widget.roomCode,
          ),
    );
    if (!isSent || !mounted) return;
    Navigator.of(context).pop();
    ref.read(toastsProvider.notifier).show(words.reportSent, ToastKind.ok);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final name = widget.name;
    final reason = _reason;
    return GameSheet(
      title: words.reportThem(name),
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          Lead(words.reportNote(name)),
          ChoiceChips<ReportReason>(
            options: {
              ReportReason.cheating: words.reportCheating,
              ReportReason.abuse: words.reportAbuse,
              ReportReason.name: words.reportName,
              ReportReason.photo: words.reportPhoto,
              ReportReason.spam: words.reportSpam,
              ReportReason.other: words.reportOther,
            },
            value: reason,
            onChanged: (reason) => setState(() => _reason = reason),
          ),
          GameField(
            label: words.reportWhat,
            hint: words.reportWhatHint,
            controller: _note,
            maxLength: _longest,
            enabled: !isBusy,
            capitalization: TextCapitalization.sentences,
          ),
          if (problem case final problem?) Notice(problem),
          GameButton(
            label: words.reportSend,
            kind: GameButtonKind.gold,
            busyLabel: isBusy ? words.pleaseWait : null,
            onPressed: reason == null ? null : () => unawaited(_send(reason)),
          ),
        ],
      ),
    );
  }
}
