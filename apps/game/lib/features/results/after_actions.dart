import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/features/talk/room_talk.dart';
import 'package:game_night/features/talk/talk_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A kind word to the others with one tap.
class CheerRow extends ConsumerWidget {
  const CheerRow(this.code, {super.key});

  final String code;

  static const _emotes = ['p_gg', 'e_clap', 'p_close', 'e_cry'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final talk = ref.watch(talkProvider(code).notifier);
    void send(QuickEmote emote) {
      if (talk.sendEmote(emote)) return;
      ref.read(toastsProvider.notifier).show(words.emoteTooSoon);
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Space.x8,
      runSpacing: Space.x8,
      children: [
        for (final id in _emotes)
          if (talk.emoteOf(id) case final emote?)
            // As wide as what is on it.
            IntrinsicWidth(
              child: emote.isPhrase
                  ? TalkKey.words(
                      words.emoteText(emote),
                      isLarge: true,
                      onPressed: () => send(emote),
                    )
                  : TalkKey.emoji(
                      emote.value,
                      label: words.sendThis(emote.value),
                      isLarge: true,
                      onPressed: () => send(emote),
                    ),
            ),
      ],
    );
  }
}

/// Where to go from a result: the room's lobby or a new match, home, and the
/// game itself once history has it.
class AfterActions extends ConsumerWidget {
  const AfterActions(this.result, {super.key});

  final GameResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final room = result.room;
    final record = result.record;
    final isHost =
        room.kind == RoomKind.casual &&
        room.hostId == ref.watch(accountProvider)?.id;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: Space.x10,
      runSpacing: Space.x10,
      children: [
        if (isHost)
          FeltPill(
            label: words.lobby,
            icon: const GameIcon(GameIcons.resultLobby),
            onPressed: () => unawaited(_openLobby(ref)),
          ),
        if (room.kind != RoomKind.casual)
          FeltPill(
            label: words.newMatch,
            icon: const GameIcon(GameIcons.bolt),
            onPressed: () => navigation.replace(newMatchOf(room)),
          ),
        FeltPill(
          label: words.home,
          icon: const GameIcon(GameIcons.resultHome),
          onPressed: navigation.home,
        ),
        if (record != null) ...[
          FeltPill(
            label: words.titleGame,
            icon: const GameIcon(GameIcons.resultCard),
            onPressed: () =>
                navigation.open(AppScreen.game.location(record.id)),
          ),
          if (record.moves?.isNotEmpty ?? false)
            FeltPill(
              label: words.titleReplay,
              icon: const GameIcon(GameIcons.play),
              onPressed: () =>
                  navigation.open(AppScreen.replay.location(record.id)),
            ),
          Builder(
            builder: (context) => FeltPill(
              label: words.share,
              icon: const GameIcon(GameIcons.resultShare),
              onPressed: () => unawaited(
                ref
                    .read(servicesProvider)
                    .sharing
                    .share(
                      '${words.shareTextOf(result)}\n'
                      '${InviteLink.game(record.id)}',
                      title: words.titleGame,
                      from: placeOf(context),
                    ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _openLobby(WidgetRef ref) async {
    final toasts = ref.read(toastsProvider.notifier);
    final failure =
        (await ref
                .read(roomProvider(result.room.code).notifier)
                .ask((rooms, id) => rooms.reopen(id)))
            .failureOrNull;
    if (failure != null) toasts.showFailure(failure);
  }
}

/// Where a player finds the next match like the one in [room].
String newMatchOf(Room room) => room.kind == RoomKind.ranked
    ? AppScreen.ranked.path
    : AppScreen.quick.location(room.game.id);
