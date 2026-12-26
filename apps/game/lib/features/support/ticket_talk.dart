import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/support/picked_pictures.dart';
import 'package:game_night/features/support/support_copies.dart';
import 'package:game_night/features/support/support_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Something the player wrote that the server doesn't show yet.
final class OutgoingMessage {
  const OutgoingMessage({
    required this.requestId,
    required this.text,
    required this.pictures,
    required this.at,
  });

  final String requestId;
  final String text;
  final List<PickedPicture> pictures;
  final DateTime at;
}

/// What a ticket is about, and everything written in it.
class TicketTalk extends ConsumerWidget {
  const TicketTalk(
    this.thread, {
    required this.sending,
    required this.onSolved,
    super.key,
  });

  final SupportThread thread;
  final List<OutgoingMessage> sending;

  /// Null when it is solved already.
  final VoidCallback? onSolved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final now = ref.watch(servicesProvider).clock.now();
    final SupportThread(:ticket, :messages) = thread;
    final arrived = {for (final message in messages) message.requestId};
    final outgoing = [
      for (final message in sending)
        if (!arrived.contains(message.requestId)) message,
    ];
    final last = messages.lastOrNull;
    final isSeen =
        outgoing.isEmpty &&
        last != null &&
        last.isMine &&
        last.event == null &&
        !(ticket.seenAt?.isBefore(last.at) ?? true);

    String title({required bool isMine, required DateTime at}) =>
        '${isMine ? words.you : words.supportTeam} · '
        '${words.whenItWas(at, now)}';

    final lines = <Widget>[
      for (final (at, message) in messages.indexed)
        if (message.event case final event?)
          _Between(
            words.eventText(event, isMine: message.isMine),
            key: ValueKey(message.id),
          )
        else
          _Message(
            key: ValueKey(message.id),
            isMine: message.isMine,
            text: message.body,
            title: at > 0 && _follows(messages[at - 1], message)
                ? null
                : title(isMine: message.isMine, at: message.at),
            pictures: [
              for (final picture in message.pictures) _Stored(picture),
            ],
          ),
      for (final (at, message) in outgoing.indexed)
        _Message(
          key: ValueKey(message.requestId),
          isMine: true,
          isSending: true,
          text: message.text,
          title: at > 0 || (last != null && last.isMine && last.event == null)
              ? null
              : title(isMine: true, at: message.at),
          pictures: [
            for (final picture in message.pictures)
              PictureThumb(
                image: picture.image,
                label: words.supportPicture,
                onPressed: null,
              ),
          ],
        ),
      if (isSeen)
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: SmallNote(words.supportSeen),
        ),
    ];

    return GameCard(
      padding: const EdgeInsets.all(Space.x12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          _About(ticket, onSolved: onSolved),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              // From the newest, so that is what stays in view.
              child: ListView.separated(
                reverse: true,
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: Space.x4),
                itemCount: lines.length,
                separatorBuilder: (_, _) => const SizedBox(height: Space.x6),
                itemBuilder: (_, at) => lines[lines.length - 1 - at],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// By the same side soon after, so it needs no name of its own.
  static bool _follows(SupportMessage before, SupportMessage message) =>
      before.event == null &&
      before.isMine == message.isMine &&
      message.at.difference(before.at).inMinutes < 10;
}

class _About extends StatelessWidget {
  const _About(this.ticket, {required this.onSolved});

  final SupportTicket ticket;
  final VoidCallback? onSolved;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetSubject(ticket.subject),
        SmallNote(
          [
            '#${ticket.id}',
            words.topicName(ticket.topic),
            words.stageName(ticket),
          ].join(' · '),
        ),
      ],
    );
    return switch (onSolved) {
      null => about,
      final onSolved when isLargeText(context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          about,
          LinkButton(words.supportSolve, onPressed: onSolved),
        ],
      ),
      final onSolved => Row(
        spacing: Space.x10,
        children: [
          Expanded(child: about),
          LinkButton(words.supportSolve, onPressed: onSolved),
        ],
      ),
    };
  }
}

/// Something that happened, in the middle.
class _Between extends StatelessWidget {
  const _Between(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.x4),
    child: SmallNote(text, textAlign: TextAlign.center),
  );
}

class _Message extends StatelessWidget {
  const _Message({
    required this.isMine,
    required this.text,
    required this.title,
    required this.pictures,
    this.isSending = false,
    super.key,
  });

  final bool isMine;
  final String text;

  /// Who and when, or null when the one above says it.
  final String? title;
  final List<Widget> pictures;
  final bool isSending;

  @override
  Widget build(BuildContext context) {
    final avatar = isMine || title == null
        ? null
        : const TeamFace(size: ChatLine.avatarSize);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x4,
      children: [
        if (text.isNotEmpty)
          ChatLine(
            text: text,
            name: title,
            avatar: avatar,
            isMine: isMine,
            isSending: isSending,
          ),
        if (pictures.isNotEmpty)
          ChatLine(
            art: Wrap(
              spacing: Space.x6,
              runSpacing: Space.x6,
              alignment: isMine ? WrapAlignment.end : WrapAlignment.start,
              children: pictures,
            ),
            name: text.isEmpty ? title : null,
            avatar: text.isEmpty ? avatar : null,
            isMine: isMine,
            isSending: isSending,
          ),
      ],
    );
  }
}

/// A picture that is on the server. A tap makes it large.
class _Stored extends ConsumerWidget {
  const _Stored(this.picture);

  final String picture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final copy = ticketPictureProvider(picture);
    final bytes = ref.watch(copy);
    final image = switch (bytes.value) {
      null => null,
      final bytes => MemoryImage(bytes),
    };
    return PictureThumb(
      image: image,
      label: words.supportPicture,
      isBroken: bytes.hasError,
      onPressed: image == null
          ? (bytes.hasError ? () => ref.invalidate(copy) : null)
          : () => unawaited(_enlarge(context, words, image)),
    );
  }

  Future<void> _enlarge(
    BuildContext context,
    AppLocalizations words,
    ImageProvider image,
  ) => showGameSheet(
    context,
    builder: (context) => GameSheet(
      title: words.supportPicture,
      onClose: Navigator.of(context).pop,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.chip),
        child: Image(
          image: image,
          fit: BoxFit.contain,
          semanticLabel: words.supportPicture,
        ),
      ),
    ),
  );
}
