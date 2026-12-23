import 'dart:ui';

import 'package:gn_design_system/src/color/board_palette.dart';
import 'package:gn_design_system/src/looks/look_art.dart';
import 'package:gn_design_system/src/looks/table_look.dart';

/// What a Ludo board is made of: wood, or the stone and paint of a premium
/// board. All of it is pictures from `tools/art/ludo`.
enum LudoLook {
  classic(ink: Color(0xFF3A1A0B), ground: Color(0xFFFFF6E2)),
  onyx(ink: Color(0xFFFFDC8A), ground: Color(0xFF1B1920)),
  mughal(ink: Color(0xFF0B4A38), ground: Color(0xFFFFFFFF)),
  truck(ink: Color(0xFF083F5E), ground: Color(0xFFFFF8E6));

  const LudoLook({required this.ink, required this.ground});

  /// The one that goes with [board].
  factory LudoLook.on(Board board) => switch (board.table) {
    null => classic,
    TableLook.onyx => onyx,
    TableLook.mughal => mughal,
    TableLook.truck => truck,
  };

  /// Marks a piece that can go, and the way to one that would be sent back.
  final Color ink;

  /// Under those marks.
  final Color ground;

  /// The empty board, with its shadow on the table.
  LookArt get board => LookArt.of(name, 'ludo');

  /// A piece of each corner in a row, the same on every board.
  static LookArt get pieces => LookArt.of('ludo', 'pieces');

  /// Of any piece.
  static LookArt get shadow => LookArt.of('ludo', 'shadow');
}
