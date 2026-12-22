import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// Rooms anyone can join, of one game or of all.
final openRoomsProvider = NotifierProvider.autoDispose
    .family<OpenRoomsNotifier, CopyView<List<OpenRoom>>, GameKind?>(
      OpenRoomsNotifier.new,
    );

final class OpenRoomsNotifier extends LiveNotifier<List<OpenRoom>> {
  OpenRoomsNotifier(this.game);

  final GameKind? game;

  @override
  Object get about => (runtimeType, game);

  @override
  Duration get every => const Duration(seconds: 10);

  @override
  CopyView<List<OpenRoom>> build() {
    // One opened or filled up, so it needn't wait for the next look.
    ref.listen(
      liveNowProvider(game).select((now) => now?.openRooms),
      (before, now) => before == null ? null : refresh(),
    );
    final view = super.build();
    if (view.value != null || game == null) return view;
    // Those of this game that the list of all games has.
    final all = ref.read(openRoomsProvider(null)).value;
    final known = [...?all?.where((room) => room.game == game)];
    return known.isEmpty ? view : CopyView(value: known);
  }

  @override
  Future<Result<List<OpenRoom>>> ask() =>
      ref.read(servicesProvider).rooms.open(game: game);
}
