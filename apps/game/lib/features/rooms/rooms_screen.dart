import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/refresh.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/home/join_sheet.dart';
import 'package:game_night/features/rooms/room_actions.dart';
import 'package:game_night/l10n/game_names.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// The rooms this player is in, those that ended a moment ago too.
final myRoomsProvider =
    NotifierProvider.autoDispose<MyRooms, CopyView<List<RoomSummary>>>(
      MyRooms.new,
    );

final class MyRooms extends LiveNotifier<List<RoomSummary>> {
  @override
  Duration get every => const Duration(seconds: 20);

  @override
  Future<Result<List<RoomSummary>>> ask() => ref
      .read(servicesProvider)
      .rooms
      .mine(statuses: RoomStatus.values.toSet());
}

class RoomsScreen extends ConsumerWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    return GamePage(
      title: words.titleRooms,
      onBack: navigation.back,
      maxWidth: GamePage.mid,
      onRefresh: () => Future.wait<void>([
        refreshAll(ref),
        ref.read(myRoomsProvider.notifier).refresh(),
      ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          const _Doors(),
          CopyArea(myRoomsProvider, icon: GameIcons.rooms, builder: _Rooms.new),
        ],
      ),
    );
  }
}

/// The ways to a room: one of others, one with a code, a new one.
class _Doors extends ConsumerWidget {
  const _Doors();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final open = ref.watch(liveNowProvider(null))?.openRooms ?? 0;
    final buttons = [
      if (ref.watch(configProvider).has(AppScreen.openRooms.feature!))
        FeltButton(
          label: words.titleOpenRooms,
          icon: open > 0 ? null : const GameIcon(GameIcons.resultGlobe),
          count: open,
          onPressed: () => navigation.open(AppScreen.openRooms.path),
        ),
      FeltButton(
        label: words.joinWithCodeShort,
        onPressed: () => unawaited(showJoinSheet(context)),
      ),
      FeltButton.gold(
        label: words.newRoomShort,
        onPressed: () => navigation.open(AppScreen.play.path),
      ),
    ];
    if (isLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: buttons,
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [for (final button in buttons) Expanded(child: button)],
      ),
    );
  }
}

class _Rooms extends ConsumerWidget {
  const _Rooms(this.all);

  final List<RoomSummary> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    // Gone at once, before the server has answered.
    final leaving = ref.watch(instantProvider);
    final rooms = [
      for (final room in all)
        if (!leaving.containsKey(leavingRoom(room))) room,
    ];
    if (rooms.isEmpty) {
      return GameCard(
        child: StatePanel(
          icon: const GameIcon(GameIcons.rooms),
          message: words.noRoomsYet,
          actionLabel: words.newRoomShort,
          onAction: () => AppNavigation.of(context).open(AppScreen.play.path),
        ),
      );
    }
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          for (final room in rooms)
            RoomSwipes(
              room,
              key: ValueKey(room.id),
              child: RoomRow(
                name: room.name,
                detail: _detail(ref, words, room),
                status: switch (room.status) {
                  RoomStatus.lobby => words.roomWaiting,
                  RoomStatus.playing => words.roomPlaying,
                  RoomStatus.finished => words.roomFinished,
                },
                mood: switch (room.status) {
                  RoomStatus.lobby => RoomMood.waiting,
                  RoomStatus.playing => RoomMood.playing,
                  RoomStatus.finished => RoomMood.finished,
                },
                onPressed: () =>
                    AppNavigation.of(context)
                        .open(AppScreen.room.location(room.code)),
              ),
            ),
          SmallNote(words.swipeRooms, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  String _detail(WidgetRef ref, AppLocalizations words, RoomSummary room) {
    final isMatch = room.matchId != null;
    final isHost = room.hostId == ref.watch(accountProvider)?.id;
    final now = ref.watch(servicesProvider).clock.now();
    return [
      words.gameName(room.game),
      words.playersCount(room.players),
      if (isMatch) words.tournamentMatch else room.code,
      if (isHost && !isMatch) words.youHost,
      if (room.closesAt case final at?)
        switch ((at.difference(now).inSeconds / 60).ceil()) {
          <= 1 => words.closesInMinute,
          final minutes => words.closesInMinutes('$minutes'),
        },
    ].join(' · ');
  }
}
