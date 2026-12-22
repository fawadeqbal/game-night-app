import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/home/ongoing_cards.dart';
import 'package:game_night/features/room/room_session.dart';

/// Asks the server again for all this phone keeps of the player, for the games
/// they can go on with, and for [also]. What is on the screen stays until the
/// answer is there.
Future<void> refreshAll(
  WidgetRef ref, {
  List<ProviderOrFamily> also = const [],
}) {
  final copies = ref.read(servicesProvider).refresh(all: true);
  for (final ProviderOrFamily live in [
    ongoingProvider,
    trafficProvider,
    ...also,
  ]) {
    ref.invalidate(live);
  }
  return copies;
}

/// The same, and the room with everyone in it.
Future<void> refreshRoom(WidgetRef ref, String code) =>
    (refreshAll(ref), ref.read(roomProvider(code).notifier).refresh()).wait;
