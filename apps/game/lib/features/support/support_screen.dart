import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/support/new_ticket_sheet.dart';
import 'package:game_night/features/support/support_copies.dart';
import 'package:game_night/features/support/support_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Writing to the team, and what was written before.
class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final tickets = ref.read(ticketsProvider.notifier);
    ref.listen(supportNewsProvider, (_, _) => unawaited(tickets.refresh()));
    return GamePage(
      title: words.titleSupport,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.mid,
      onRefresh: tickets.refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          GameCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Lead(words.supportLead),
                GameButton(
                  label: words.supportNew,
                  kind: GameButtonKind.gold,
                  icon: const GameIcon(GameIcons.pen),
                  onPressed: () => unawaited(showNewTicketSheet(context)),
                ),
              ],
            ),
          ),
          CopyArea(
            ticketsProvider,
            icon: GameIcons.chat,
            builder: _Tickets.new,
          ),
        ],
      ),
    );
  }
}

class _Tickets extends ConsumerWidget {
  const _Tickets(this.tickets);

  final List<SupportTicket> tickets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final now = ref.watch(servicesProvider).clock.now();
    return GameCard(
      child: tickets.isEmpty
          ? StatePanel(
              icon: const GameIcon(GameIcons.chat),
              message: words.supportNone,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.x8,
              children: [
                SectionTitle(words.supportYours),
                for (final ticket in tickets)
                  RoomRow(
                    key: ValueKey(ticket.id),
                    name: ticket.subject,
                    detail: [
                      words.topicName(ticket.topic),
                      words.whenItWas(ticket.lastAt, now),
                    ].join(' · '),
                    status: words.stageName(ticket),
                    mood: moodOf(ticket),
                    onPressed: () =>
                        AppNavigation.of(context)
                            .open(AppScreen.support.location('${ticket.id}')),
                  ),
              ],
            ),
    );
  }
}
