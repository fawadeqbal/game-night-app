import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// How busy each coin table of a game is, by its stake. Asked again now and
/// then while the tables are on the screen.
final tableTrafficProvider = NotifierProvider.autoDispose
    .family<TableTrafficNotifier, Map<int, TableTraffic>, GameKind>(
      TableTrafficNotifier.new,
    );

final class TableTrafficNotifier extends Notifier<Map<int, TableTraffic>> {
  TableTrafficNotifier(this.game);

  final GameKind game;

  static const _every = Duration(seconds: 20);

  @override
  Map<int, TableTraffic> build() {
    if (ref.watch(isOnlineProvider) && ref.watch(isVisibleProvider)) {
      unawaited(Future(_ask));
      final next = Timer.periodic(_every, (_) => unawaited(_ask()));
      ref.onDispose(next.cancel);
    }
    return stateOrNull ?? const {};
  }

  Future<void> _ask() async {
    if (!ref.mounted) return;
    final result = await ref.read(servicesProvider).matchmaking.tables(game);
    if (!ref.mounted) return;
    if (result case Ok(:final value)) {
      state = {for (final table in value) table.stake: table};
    }
  }
}
