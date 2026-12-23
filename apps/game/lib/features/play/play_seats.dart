import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/talking.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// [player] as their card shows them. [gap] is what is behind the card, and
/// [color] theirs when the game doesn't go by seats.
SeatInfo seatInfoOf(
  WidgetRef ref,
  PlayTable table,
  RoomPlayer player,
  AppLocalizations words, {
  required Color gap,
  Color? color,
  bool hasMarker = true,
}) {
  final note = playGames[table.view.room.game]!.seat(table, player, words);
  return SeatInfo(
    name: table.isMe(player) ? words.you : player.name,
    initialOf: player.name,
    color: color ?? PlayerAvatar.seatColor(player.seat),
    image: ref.watch(playerPhotoProvider(player.userId)),
    isTalking: ref.watch(
      talkingProvider.select((talking) => talking.contains(player.userId)),
    ),
    line: note.line,
    progress: note.progress,
    marker: hasMarker ? note.marker : null,
    gap: gap,
    me: table.isMe(player),
    state: switch (note.look) {
      SeatLook.waiting => SeatState.waiting,
      SeatLook.active => SeatState.active,
      SeatLook.done => SeatState.done,
      SeatLook.out => SeatState.out,
    },
  );
}
