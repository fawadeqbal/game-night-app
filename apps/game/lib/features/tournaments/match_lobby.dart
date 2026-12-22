import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/features/rules/how_to_play.dart';
import 'package:game_night/features/talk/talk_strip.dart';
import 'package:game_night/features/talk/watchers.dart';
import 'package:game_night/features/tournaments/match_cup.dart';
import 'package:game_night/features/tournaments/match_dock.dart';
import 'package:game_night/features/tournaments/match_start.dart';
import 'package:game_night/features/tournaments/match_words.dart';
import 'package:game_night/features/voice/voice_strip.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/rules_words.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Before a tournament match: the two who play, and who of them is ready. The
/// game begins on both phones when both are.
class MatchLobby extends ConsumerWidget {
  const MatchLobby(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(roomProvider(code)).snapshot;
    if (snapshot == null) return const SizedBox.shrink();
    final words = AppLocalizations.of(context);
    final RoomSnapshot(:room, :players) = snapshot;
    final me = ref.watch(accountProvider)?.id;
    final of = ref.watch(cupOfMatchProvider(room.matchId!));
    final ready = ref.watch(matchReadyProvider(room.code));
    final size = MatchFace.faceSize(context);
    return KeepAwake(
      child: GamePage(
        title: words.titleTournament,
        onBack: AppNavigation.of(context).back,
        actions: [HowToButton(room.rules)],
        maxWidth: LitCard.maxWidth,
        dock: MatchStartDock(snapshot, label: words.matchStart),
        onRefresh: () => refreshRoom(ref, room.code),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x16,
          children: [
            RoomStrip.page(
              start: [
                ChatButton(room.code),
                WatchersButton(room.code),
                VoiceStrip(room.code),
              ],
              middle: TalkPops(room.code),
              end: [EmoteButton(room.code)],
            ),
            LitCard(
              colors: cupColors(context),
              isGrand: true,
              child: Column(
                spacing: Space.x12,
                children: [
                  Text(of == null ? room.name : words.matchTitle(of)),
                  LitTitle(
                    (of?.match.replays ?? 0) > 0
                        ? words.matchReplay
                        : words.matchDay,
                  ),
                  MatchFaces([
                    for (final player in players)
                      MatchFace(
                        avatar: PlayerAvatar(
                          userId: player.userId,
                          name: player.name,
                          seat: player.seat,
                          size: size,
                          ring: MatchFace.ring,
                        ),
                        name: player.userId == me ? words.you : player.name,
                        note: ready.contains(player.userId)
                            ? LevelChip(
                                words.matchIsReady,
                                icon: GameIcons.resultCheck,
                              )
                            : LevelChip(
                                words.matchNotReady,
                                icon: GameIcons.clock,
                              ),
                      ),
                  ]),
                  Text(
                    [
                      '${words.rulesLine(room.rules)}.',
                      if (of != null) words.howToWin(of.tournament),
                    ].join(' '),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            if (of != null) Center(child: BackToCup(of)),
          ],
        ),
      ),
    );
  }
}

/// The colours of everything about a tournament's match.
StepColors cupColors(BuildContext context) {
  final GameColors(:trophy, :trophyHi) = GameColors.of(context);
  return (light: trophyHi, dark: trophy);
}
