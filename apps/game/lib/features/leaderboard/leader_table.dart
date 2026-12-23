import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/features/profile/open_player.dart';
import 'package:game_night/features/results/result_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// One player on a [LeaderTable].
typedef BoardLine = ({
  int place,
  String userId,
  String name,
  String note,
  String value,
  Widget? tag,
  bool isMe,
});

/// A leaderboard: the player's own line, the first three on blocks, then the
/// rest.
class LeaderTable extends ConsumerWidget {
  const LeaderTable(
    this.lines, {
    required this.unit,
    required this.notOn,
    super.key,
  });

  /// From the first to the last.
  final List<BoardLine> lines;

  /// What the numbers are.
  final String unit;

  /// Shown when the player isn't one of [lines].
  final String notOn;

  static const _onBlocks = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final rest = lines.skip(_onBlocks).toList();
    final mine = lines.where((line) => line.isMe).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x6,
      children: [
        if (mine == null) FeltNote(notOn) else _row(context, mine),
        const SizedBox(height: Space.x8),
        Center(
          child: Podium(
            players: [
              for (final line in lines.take(_onBlocks))
                PodiumPlayer(
                  name: line.name,
                  color: PlayerAvatar.colorOf(line.userId),
                  image: ref.watch(playerPhotoProvider(line.userId)),
                  frame: ref.watch(playerFrameProvider(line.userId)),
                  place: line.place,
                  placeLabel: words.place(line.place),
                  score: line.value,
                  unit: unit,
                  me: line.isMe,
                  onOpen: () => openPlayer(context, line.userId),
                ),
            ],
          ),
        ),
        const SizedBox(height: Space.x8),
        LongColumn(
          count: rest.length,
          spacing: Space.x6,
          builder: (context, at) {
            final row = _row(context, rest[at]);
            // The player's own place can be far below the others.
            final isApart =
                at > 0 &&
                rest[at].isMe &&
                rest[at].place - rest[at - 1].place > 1;
            return !isApart
                ? row
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: Space.x6,
                    children: [const StandingGap(), row],
                  );
          },
        ),
      ],
    );
  }

  Widget _row(BuildContext context, BoardLine line) => StandingRow(
    place: line.place,
    avatar: PlayerAvatar(userId: line.userId, name: line.name),
    name: line.name,
    note: line.note,
    points: line.value,
    tag: line.tag,
    isMe: line.isMe,
    onOpen: () => openPlayer(context, line.userId),
  );
}
