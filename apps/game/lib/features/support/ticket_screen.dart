import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/support/new_ticket_sheet.dart';
import 'package:game_night/features/support/picked_pictures.dart';
import 'package:game_night/features/support/support_copies.dart';
import 'package:game_night/features/support/ticket_talk.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// One ticket: the talk with the team, live.
class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen(this.id, {super.key});

  final int id;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen>
    with PicksPictures<TicketScreen> {
  /// With less than this the page scrolls as a whole, such as with a keyboard
  /// on a small phone.
  static double _leastHeight(BuildContext context) =>
      isLargeText(context) ? 400 : 240;

  final _text = TextEditingController();
  final _focus = FocusNode();
  var _sending = <OutgoingMessage>[];

  /// One that didn't get through. Sent again as it was, it keeps its id: the
  /// server may have it, and only its answer got lost.
  OutgoingMessage? _failed;

  SupportRepository get _support => ref.read(servicesProvider).support;

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<Result<void>> _store(OutgoingMessage message) async =>
      switch (await storePictures(_support, message.pictures)) {
        Ok(value: final places) => await _support.reply(
          widget.id,
          body: message.text,
          requestId: message.requestId,
          pictures: places,
        ),
        Err(:final failure) => Err(failure),
      };

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty && pictures.isEmpty) return;
    final toasts = ref.read(toastsProvider.notifier);
    final ticket = ref.read(ticketProvider(widget.id).notifier);
    final message = OutgoingMessage(
      requestId: _failed?.text == text
          ? _failed!.requestId
          : _support.newRequestId(),
      text: text,
      pictures: pictures,
      at: ref.read(servicesProvider).clock.now(),
    );
    _failed = null;
    _text.clear();
    // The keyboard stays for the next one.
    _focus.requestFocus();
    setState(() {
      pictures = [];
      _sending = [..._sending, message];
    });
    final result = await _store(message);
    if (result.isOk) await ticket.refresh();
    if (!mounted) return;
    setState(
      () => _sending = [
        for (final other in _sending)
          if (other != message) other,
      ],
    );
    if (result case Err(:final failure)) {
      toasts.showFailure(failure);
      // Back where it was written, unless something new is there.
      if (_text.text.isEmpty && pictures.isEmpty) {
        _failed = message;
        _text.text = message.text;
        setState(() => pictures = message.pictures);
      }
    }
  }

  Future<void> _solve() async {
    final result = await _support.solve(widget.id);
    if (!mounted) return;
    if (result case Err(:final failure)) {
      return ref.read(toastsProvider.notifier).showFailure(failure);
    }
    await ref.read(ticketProvider(widget.id).notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final copy = ticketProvider(widget.id);
    final thread = ref.watch(copy).value;
    return GamePage(
      title: words.titleSupport,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      leastHeight: _leastHeight(context),
      dock: switch (thread?.ticket.stage) {
        null => null,
        SupportStage.closed => ActionDock(
          note: words.supportIsClosed,
          child: DockButton(
            label: words.supportNew,
            onPressed: () => unawaited(showNewTicketSheet(context)),
          ),
        ),
        _ => ActionDock(child: _form(words)),
      },
      child: CopyArea(
        copy,
        icon: GameIcons.chat,
        builder: (thread) => thread == null
            ? GameCard(
                child: StatePanel(
                  icon: const GameIcon(GameIcons.chat),
                  message: words.supportGone,
                ),
              )
            : TicketTalk(
                thread,
                sending: _sending,
                onSolved: thread.ticket.stage.isDone
                    ? null
                    : () => unawaited(_solve()),
              ),
      ),
    );
  }

  Widget _form(AppLocalizations words) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.x8,
    children: [
      if (pictures.isNotEmpty) pickedRow(),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: Space.x4,
        children: [
          GameIconButton(
            icon: const GameIcon(GameIcons.CAM, size: 24),
            label: words.supportAddPicture,
            onPressed: () => unawaited(pickPicture()),
          ),
          Expanded(
            child: GameField(
              label: words.message,
              controller: _text,
              focusNode: _focus,
              hint: words.supportMessageHint,
              isBare: true,
              lines: (1, 4),
              maxLength: SupportRules.longestMessage,
              capitalization: TextCapitalization.sentences,
            ),
          ),
          GameButton(
            label: words.send,
            kind: GameButtonKind.gold,
            fullWidth: false,
            onPressed: () => unawaited(_send()),
          ),
        ],
      ),
    ],
  );
}
