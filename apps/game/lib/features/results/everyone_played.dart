import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/results/game_hero.dart';
import 'package:game_night/features/results/results_session.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Everyone in a finished game, best first, with how each of them played.
class EveryonePlayed extends StatelessWidget {
  const EveryonePlayed(
    this.result, {
    required this.userId,
    required this.isBot,
    super.key,
  });

  final GameResult result;

  /// Who is told that a row is theirs.
  final String? userId;
  final bool Function(String userId) isBot;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final GameResult(:snapshot, :outcome, :gone, :room) = result;
    final notes = {
      for (final note
          in playGames[room.game]?.results(snapshot, words) ??
              const <ScoreNote>[])
        note.player.userId: note,
    };
    return ResultRowsCard(
      title: words.howEveryonePlayed,
      rows: [
        for (final side in outcome.sides)
          for (final player in side.players)
            GameResultRow(
              player: player,
              place: side.place,
              game: room.game,
              isMe: player.userId == userId,
              isBot: isBot(player.userId),
              note: [
                if (player.hasLeft)
                  words.leftDuringGame
                else
                  ?notes[player.userId]?.detail,
                if (gone.contains(player.userId)) words.leftRoomNote,
              ].join(' · '),
              parts: notes[player.userId]?.parts ?? const [],
            ),
      ],
    );
  }
}

/// One player in the list of how everyone played.
class GameResultRow extends ConsumerWidget {
  const GameResultRow({
    required this.player,
    required this.place,
    required this.game,
    required this.isMe,
    required this.isBot,
    required this.note,
    required this.parts,
    super.key,
  });

  final OutcomePlayer player;
  final int place;
  final GameKind game;
  final bool isMe;
  final bool isBot;
  final String note;
  final List<(String, ScoreTone)> parts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return ResultRow(
      place: player.hasLeft ? '–' : '$place',
      name: player.name,
      color: seatColorOf(player),
      image: photoOf(ref, player),
      frame: frameOf(ref, player),
      score: game.scoreText(player.score),
      note: note.isEmpty ? null : note,
      tag: isMe
          ? words.you
          : isBot
          ? words.bot
          : null,
      extra: parts.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: Space.x6),
              child: ScoreParts(parts),
            ),
      winner: place == 1 && !player.hasLeft,
      me: isMe,
    );
  }
}
