import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/features/support/picked_pictures.dart';
import 'package:game_night/features/support/support_copies.dart';
import 'package:game_night/features/support/support_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Asks the team something new.
Future<void> showNewTicketSheet(BuildContext context) =>
    showGameSheet(context, builder: (_) => const _NewTicket());

class _NewTicket extends ConsumerStatefulWidget {
  const _NewTicket();

  @override
  ConsumerState<_NewTicket> createState() => _NewTicketState();
}

class _NewTicketState extends ConsumerState<_NewTicket>
    with Submitting<_NewTicket>, PicksPictures<_NewTicket> {
  final _subject = TextEditingController();
  final _body = TextEditingController();
  SupportTopic? _topic;

  /// The same for every try, so that one that got through isn't sent twice.
  late final _requestId = ref.read(servicesProvider).support.newRequestId();

  @override
  void dispose() {
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  bool get _isReady =>
      _topic != null &&
      _subject.text.trim().length >= SupportRules.shortestSubject &&
      _body.text.trim().isNotEmpty;

  Future<Result<int>> _open(SupportRepository support) async =>
      switch (await storePictures(support, pictures)) {
        Ok(value: final places) => await support.open(
          topic: _topic!,
          subject: _subject.text.trim(),
          body: _body.text.trim(),
          requestId: _requestId,
          pictures: places,
        ),
        Err(:final failure) => Err(failure),
      };

  Future<void> _send() async {
    final navigation = AppNavigation.of(context);
    final support = ref.read(servicesProvider).support;
    int? id;
    final isSent = await submit(() async {
      final result = await _open(support);
      id = result.valueOrNull;
      return result;
    });
    if (!isSent || !mounted) return;
    unawaited(ref.read(ticketsProvider.notifier).refresh());
    // This also closes the sheet.
    navigation.open(AppScreen.support.location('$id'));
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    void typed(String _) => setState(() {});
    return GameSheet(
      title: words.supportNew,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          ChoiceField<SupportTopic>(
            label: words.supportAbout,
            options: {
              for (final topic in SupportTopic.values)
                topic: words.topicName(topic),
            },
            value: _topic,
            onChanged: (topic) => setState(() => _topic = topic),
          ),
          GameField(
            label: words.supportSubject,
            hint: words.supportSubjectHint,
            controller: _subject,
            maxLength: SupportRules.longestSubject,
            enabled: !isBusy,
            action: TextInputAction.next,
            capitalization: TextCapitalization.sentences,
            onChanged: typed,
          ),
          GameField(
            label: words.supportWhat,
            hint: words.supportWhatHint,
            controller: _body,
            maxLength: SupportRules.longestMessage,
            enabled: !isBusy,
            lines: (3, 7),
            capitalization: TextCapitalization.sentences,
            onChanged: typed,
          ),
          if (canPick) ...[
            if (pictures.isNotEmpty) pickedRow(),
            if (pictures.length < SupportRules.mostPictures && !isBusy)
              GameButton(
                label: words.supportAddPicture,
                kind: GameButtonKind.soft,
                icon: const GameIcon(GameIcons.CAM),
                onPressed: () => unawaited(pickPicture()),
              ),
          ] else
            SmallNote(words.supportSaveForPictures),
          if (problem case final problem?) Notice(problem),
          GameButton(
            label: words.supportSend,
            kind: GameButtonKind.gold,
            busyLabel: isBusy ? words.pleaseWait : null,
            onPressed: _isReady ? () => unawaited(_send()) : null,
          ),
        ],
      ),
    );
  }
}
