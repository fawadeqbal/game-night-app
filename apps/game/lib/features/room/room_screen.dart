import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/play/play_screen.dart';
import 'package:game_night/features/play/play_session.dart';
import 'package:game_night/features/quick/search_screen.dart';
import 'package:game_night/features/results/results_screen.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/features/results/rewards_session.dart';
import 'package:game_night/features/room/game_start.dart';
import 'package:game_night/features/room/lobby_screen.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/room/room_news.dart';
import 'package:game_night/features/room/room_session.dart';
import 'package:game_night/features/room/start_steps.dart';
import 'package:game_night/features/shell/closed_screens.dart';
import 'package:game_night/features/talk/room_talk.dart';
import 'package:game_night/features/tournaments/match_lobby.dart';
import 'package:game_night/features/voice/voice_session.dart';
import 'package:game_night/features/voice/voice_words.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A room from its lobby to its results. The room itself says which of them is
/// on, so every player moves on together.
class RoomScreen extends ConsumerStatefulWidget {
  const RoomScreen(this.code, {super.key});

  final String code;

  @override
  ConsumerState<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends ConsumerState<RoomScreen> {
  late final StreamSubscription<RoomUpdate> _news;
  late final OwnLine _ownLine;
  final _reporter = RoomReporter();

  @override
  void initState() {
    super.initState();
    _ownLine = ref.read(ownLineProvider.notifier);
    _news = ref.read(roomProvider(widget.code).notifier).updates.listen(_tell);
    // Known by the time someone wants to add one, and what was said stays
    // from the lobby to the results.
    ref
      ..listenManual(botsProvider, (_, _) {})
      ..listenManual(talkProvider(widget.code), (_, _) {})
      ..listenManual(voiceProvider(widget.code), _onVoice)
      // They remember the game, to tell what it came to.
      ..listenManual(resultProvider(widget.code), (_, _) {})
      ..listenManual(rewardsProvider(widget.code), (_, _) {})
      ..listenManual(
        roomProvider(widget.code),
        (_, view) => _onLine(view),
        fireImmediately: true,
      );
  }

  void _tell(RoomUpdate update) {
    final me = ref.read(accountProvider)?.id;
    if (!mounted || me == null) return;
    final text = _reporter.about(
      update,
      words: AppLocalizations.of(context),
      userId: me,
    );
    if (text != null) ref.read(toastsProvider.notifier).show(text);
  }

  void _onVoice(RoomVoice? before, RoomVoice now) {
    final text = AppLocalizations.of(context).voiceNews(before, now);
    if (text != null) ref.read(toastsProvider.notifier).show(text);
  }

  @override
  void dispose() {
    unawaited(_news.cancel());
    _ownLine.set(this, isUp: null);
    super.dispose();
  }

  /// Over [ConnectionHost]'s head: at a table nearby the internet doesn't
  /// matter, but the line to its phone does.
  void _onLine(RoomView view) {
    if (!ref.read(roomLineProvider(widget.code)).isNearby) return;
    final isUp = view.failure == null || view.end != null;
    _ownLine.set(this, isUp: isUp);
  }

  void _onEnd(RoomEnd? end) {
    final navigation = AppNavigation.of(context);
    switch (end) {
      case RoomEnd.notJoined:
        navigation.replace(
          AppScreen.join.location(widget.code),
          isSeamless: true,
        );
      case RoomEnd.left:
        navigation.home();
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = roomProvider(widget.code);
    ref.listen(provider.select((room) => room.end), (_, end) => _onEnd(end));
    final words = AppLocalizations.of(context);
    final room = ref.watch(provider);
    return switch (room) {
      RoomView(end: RoomEnd.notJoined || RoomEnd.left) => _opening(words),
      RoomView(:final end?) => _RoomEnded(widget.code, end),
      // The end waits for the last move to cross the board.
      RoomView(:final snapshot?) => _open(
        ref.watch(playProvider(widget.code))?.room ?? snapshot.room,
        ref.watch(gameStartProvider(widget.code)),
      ),
      RoomView(:final failure?) => ClosedScreen(
        bar: words.titleRoom,
        title: words.roomNotOpened,
        body: words.problem(failure),
        buttons: [
          GameButton(
            label: words.tryAgain,
            kind: GameButtonKind.gold,
            onPressed: () => ref.read(provider.notifier).refresh(),
          ),
        ],
      ),
      _ => _opening(words),
    };
  }

  /// Each part of a room takes its line here when it is built.
  Widget _open(Room room, GameStart? start) => switch (room.status) {
    _ when start != null => StartSteps(
      widget.code,
      start,
      key: ValueKey(start.room.round),
    ),
    RoomStatus.lobby when room.matchId != null => MatchLobby(widget.code),
    RoomStatus.lobby when room.kind == RoomKind.casual => LobbyScreen(
      widget.code,
    ),
    RoomStatus.lobby => RoomSearch(room, key: ValueKey(room.code)),
    RoomStatus.playing when playGames.containsKey(room.game) => PlayScreen(
      widget.code,
    ),
    RoomStatus.finished => ResultsScreen(widget.code),
    _ => const NotReadyScreen(AppScreen.room),
  };

  Widget _opening(AppLocalizations words) => GamePage(
    title: words.titleRoom,
    onBack: AppNavigation.of(context).back,
    centered: true,
    child: LoadingDie(words.openingRoom(widget.code)),
  );
}

class _RoomEnded extends ConsumerWidget {
  const _RoomEnded(this.code, this.end);

  final String code;
  final RoomEnd end;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final isNearby = ref.watch(roomLineProvider(code)).isNearby;
    if (isNearby) {
      return ClosedScreen(
        bar: words.titleNearby,
        title: words.nearbyClosed,
        body: end == RoomEnd.removed
            ? words.nearbyRemoved
            : words.nearbyClosedBody,
        buttons: [
          GameButton(
            label: words.titleNearby,
            kind: GameButtonKind.gold,
            onPressed: () => navigation.replace(AppScreen.nearby.path),
          ),
          GameButton(
            label: words.goHome,
            kind: GameButtonKind.secondary,
            fullWidth: true,
            onPressed: navigation.home,
          ),
        ],
      );
    }
    return ClosedScreen(
      bar: words.titleRoom,
      title: words.roomClosed,
      body: switch (end) {
        RoomEnd.closedAfterGame => words.roomClosedAfterGame(code),
        RoomEnd.removed => words.roomRemovedBody,
        _ => words.roomClosedBody(code),
      },
      buttons: [
        if (end == RoomEnd.closedAfterGame)
          GameButton(
            label: words.myGames,
            kind: GameButtonKind.gold,
            onPressed: () => navigation.open(AppScreen.history.path),
          )
        else
          GameButton(
            label: words.goHome,
            kind: GameButtonKind.gold,
            onPressed: navigation.home,
          ),
        GameButton(
          label: words.titleNewRoom,
          kind: GameButtonKind.secondary,
          fullWidth: true,
          onPressed: () => navigation.replace(AppScreen.play.path),
        ),
      ],
    );
  }
}
