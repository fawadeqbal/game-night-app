import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/history/saved_game_row.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

typedef _Rounds = ({String roomId, int upTo});

final _earlierProvider = FutureProvider.autoDispose
    .family<List<GameRecord>, _Rounds>((ref, rounds) async {
      final history = ref.watch(servicesProvider).history;
      final games = await history.earlierIn(rounds.roomId, round: rounds.upTo);
      // Nice to have, so without a connection there is just nothing.
      return games.valueOrNull ?? const [];
    });

/// What the player played in this room before, up to round [upTo]. Nothing
/// while there is nothing to show.
class EarlierGames extends ConsumerWidget {
  const EarlierGames(this.code, this.roomId, {required this.upTo, super.key});

  final String code;
  final String roomId;
  final int upTo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Nobody keeps the games of a table nearby.
    if (upTo < 1 || ref.watch(roomLineProvider(code)).isNearby) {
      return const SizedBox.shrink();
    }
    final games = ref.watch(_earlierProvider((roomId: roomId, upTo: upTo)));
    final history = GameHistory(
      games.value ?? const [],
      userId: ref.watch(accountProvider)?.id ?? '',
    );
    if (history.played == 0) return const SizedBox.shrink();
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x8,
        children: [
          SectionTitle(AppLocalizations.of(context).earlierInRoom),
          for (final (record, outcome) in history.games)
            SavedGameRow(record, outcome, key: ValueKey(record.id)),
        ],
      ),
    );
  }
}
