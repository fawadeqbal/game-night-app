import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:game_night/features/play/board_size.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Who the row over the board shows.
enum LudoRow {
  everyone,

  /// The players are beside their corners, and this has both teams.
  teams,

  /// The players are beside their corners, and the board has the room.
  none,
}

/// How big the board and the die are on a screen, and where the players are.
@immutable
final class LudoLayout {
  const LudoLayout._({
    required this.row,
    required this.board,
    required this.die,
  });

  /// The players sit beside their corners if the board can stay nearly as big
  /// as it would be without them.
  factory LudoLayout.of(BuildContext context, {required bool hasTeams}) {
    final media = MediaQuery.of(context);
    final metrics = FrameMetrics.of(context);
    final width = media.size.width - 2 * metrics.pad - media.padding.horizontal;
    final wide = width / LudoBoardView.aspect;
    final free = metrics.boardHeight(media) - BoardSize.lineOf(context);
    double heightFor(LudoRow row) => switch (row) {
      LudoRow.everyone => free,
      LudoRow.teams => free - _cornersIn(context),
      LudoRow.none =>
        free + metrics.players + metrics.rowGap - _cornersIn(context),
    };
    final least = _leastShare * math.min(wide, free);
    final row = [if (hasTeams) LudoRow.teams, LudoRow.none].firstWhere(
      (row) => heightFor(row) >= least,
      orElse: () => LudoRow.everyone,
    );
    final height = math.max(math.min(wide, heightFor(row)), _smallest);
    final under =
        (heightFor(row) - height) / 2 + FrameMetrics.underBoard - _overDie;
    return LudoLayout._(
      row: row,
      board: Size(height * LudoBoardView.aspect, height),
      die: smallestDie + under.clamp(0, _mostLift).floorToDouble(),
    );
  }

  static double _cornersIn(BuildContext context) =>
      2 * (CornerSeat.heightIn(context) + cornerGap);

  static const double smallestDie = 58;
  static const double _mostLift = 30;
  static const double _overDie = 10;
  static const double _smallest = 180;

  /// Between the board and the players beside it.
  static const double cornerGap = 8;

  /// The board gives up this much for them, and no more.
  static const _leastShare = .84;

  final LudoRow row;
  final Size board;
  final double die;

  bool get hasCorners => row != LudoRow.everyone;
}
