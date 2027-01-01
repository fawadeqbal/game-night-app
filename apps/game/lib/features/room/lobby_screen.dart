import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/history/earlier_games.dart';
import 'package:game_night/features/room/lobby_players.dart';
import 'package:game_night/features/room/lobby_settings.dart';
import 'package:game_night/features/room/room_invite.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/features/rules/how_to_play.dart';
import 'package:game_night/features/talk/talk_strip.dart';
import 'package:game_night/features/voice/voice_strip.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Before the game: who is here, how others get in, and what will be played.
/// The host changes things and starts; everyone sees it at once.
class LobbyScreen extends ConsumerWidget {
  const LobbyScreen(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lobby = ref.watch(lobbyProvider(code));
    if (lobby == null) return const SizedBox.shrink();
    final words = AppLocalizations.of(context);
    final room = GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RoomInvite(lobby),
          const SizedBox(height: Space.x26),
          LobbyPlayers(lobby),
        ],
      ),
    );
    final settings = LobbySettings(lobby);
    return KeepAwake(
      child: GamePage(
        title: words.titleRoom,
        onBack: AppNavigation.of(context).back,
        actions: [HowToButton(lobby.room.rules)],
        dock: ActionDock(child: _Start(lobby)),
        onRefresh: () => refreshRoom(ref, code),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x12,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: Surfaces.sheetMaxWidth,
                ),
                child: RoomStrip.page(
                  start: [ChatButton(code), VoiceStrip(code)],
                  middle: TalkPops(code),
                ),
              ),
            ),
            SideBySide(room, settings),
            if (lobby.room.matchId == null)
              EarlierGames(code, lobby.room.id, upTo: lobby.room.round),
          ],
        ),
      ),
    );
  }
}

/// The host's button, or what everyone waits for.
class _Start extends ConsumerStatefulWidget {
  const _Start(this.lobby);

  final Lobby lobby;

  @override
  ConsumerState<_Start> createState() => _StartState();
}

class _StartState extends ConsumerState<_Start> with Submitting {
  Future<void> _start() async {
    await submit(
      () => ref
          .read(roomProvider(widget.lobby.room.code).notifier)
          .ask((rooms, id) => rooms.start(id)),
      handles: (failure) {
        ref.read(toastsProvider.notifier).showFailure(failure);
        return true;
      },
    );
    if (problem case final problem? when mounted) {
      ref.read(toastsProvider.notifier).show(problem, ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final lobby = widget.lobby;
    if (!lobby.isHost) {
      return WaitingStrip(
        words.waitingForHost(lobby.host?.name ?? words.someone),
      );
    }
    final isNearby = ref.watch(roomLineProvider(lobby.room.code)).isNearby;
    // Alone there is Vs computer. A table nearby is for company.
    final start = isNearby && lobby.start == LobbyStart.solo
        ? LobbyStart.needsTwo
        : lobby.start;
    final label = switch (start) {
      LobbyStart.solo => words.startSolo,
      LobbyStart.together => words.startTogether('${lobby.players.length}'),
      LobbyStart.singles => words.startSingles,
      LobbyStart.singlesNotDoubles => words.startSinglesOfTwo,
      LobbyStart.doubles => words.startDoubles,
      LobbyStart.teams => words.startTeams,
      LobbyStart.needsTwo => words.needsSecondPlayer(
        words.gameName(lobby.room.game),
      ),
      LobbyStart.needsFour => words.needsFourPlayers,
      LobbyStart.teamsNeedFour => words.teamsNeedFourPlayers,
      LobbyStart.cardsNeedFour => words.cardsNeedFourPlayers,
      LobbyStart.cardsNeedThree => words.cardsNeedThreePlayers,
    };
    if (!start.isReady) return WaitingStrip(label);
    return GameButton(
      label: label,
      kind: GameButtonKind.gold,
      busyLabel: isBusy ? words.starting : null,
      onPressed: () => unawaited(_start()),
    );
  }
}
