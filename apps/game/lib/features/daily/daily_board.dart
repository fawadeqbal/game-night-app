import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/daily/daily_progress.dart';
import 'package:game_night/features/leaderboard/leader_table.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Who solved the shot of [day]: friends first, or everyone.
class DailyStandings extends ConsumerStatefulWidget {
  const DailyStandings(this.day, {super.key});

  final String day;

  @override
  ConsumerState<DailyStandings> createState() => _DailyStandingsState();
}

class _DailyStandingsState extends ConsumerState<DailyStandings> {
  bool? _isFriends;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final isGuest =
        ref.watch(accountProvider.select((account) => account?.isGuest)) ??
        false;
    // A guest has no friends yet.
    final isFriends = _isFriends ?? !isGuest;
    // A result that the server just counted is on it too.
    ref.listen(
      dailyCopyProvider.select((copy) => copy.value?.best?.shots),
      (_, _) => unawaited(
        ref.read(dailyBoardProvider(widget.day).notifier).refresh(),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        FeltHeading(words.dlyBoard),
        FeltPills(
          options: {true: words.titleFriends, false: words.everyone},
          value: isFriends,
          onChanged: (choice) => setState(() => _isFriends = choice),
        ),
        CopyArea(
          dailyBoardProvider(widget.day),
          icon: GameIcons.trophy,
          builder: (board) => _Table(
            board,
            isFriends: isFriends,
            isGuest: isGuest,
          ),
        ),
      ],
    );
  }
}

class _Table extends ConsumerWidget {
  const _Table(this.board, {required this.isFriends, required this.isGuest});

  final DailyBoard board;
  final bool isFriends;
  final bool isGuest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final me = ref.watch(accountProvider.select((account) => account?.id));
    final rows = isFriends ? board.friends : board.everyone;
    final isOnlyMe = rows.every((row) => row.userId == me);
    if (isGuest) {
      if (isFriends || isOnlyMe) {
        return _Nobody(
          words.dlyGuest,
          action: words.titleSave,
          onAction: () => navigation.open(AppScreen.save.path),
        );
      }
    } else if (isFriends && isOnlyMe) {
      return _Nobody(
        words.dlyFriendsNone,
        action: words.findFriends,
        onAction: () => navigation.open(AppScreen.friends.path),
      );
    } else if (rows.isEmpty) {
      return _Nobody(words.dlyNobody);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x10,
      children: [
        FeltNote(words.dlyPlayers(board.players)),
        LeaderTable(
          [
            for (final row in rows)
              (
                place: row.place,
                userId: row.userId,
                name: row.name,
                note: words.dlyOnTry('${row.attempt}'),
                value: '${row.shots}',
                tag: null,
                isMe: row.userId == me,
              ),
          ],
          unit: words.dlyShots,
          notOn: words.dlyNotOn,
        ),
      ],
    );
  }
}

/// An empty table, and how to change that.
class _Nobody extends StatelessWidget {
  const _Nobody(this.message, {this.action, this.onAction});

  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => GameCard(
    child: StatePanel(
      icon: const GameIcon(GameIcons.trophy),
      message: message,
      actionLabel: action,
      onAction: onAction,
    ),
  );
}
