import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/new_room/choose_game_screen.dart';
import 'package:game_night/features/new_room/new_room_screen.dart';
import 'package:gn_domain/gn_domain.dart';

/// A new room for the game in the address. An address without one, or with a
/// game that is switched off, first asks which game.
class NewRoomGate extends ConsumerWidget {
  const NewRoomGate(this.gameId, {super.key});

  final String? gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = GameKind.fromId(gameId ?? '');
    return game != null && ref.watch(configProvider).isOn(game, PlayMode.room)
        ? NewRoomScreen(game)
        : const ChooseGameScreen();
  }
}
