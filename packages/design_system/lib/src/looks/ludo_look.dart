import 'package:gn_design_system/src/color/board_palette.dart';
import 'package:gn_design_system/src/looks/look_art.dart';
import 'package:gn_design_system/src/looks/table_look.dart';

/// What a Ludo board is made of: wood, or the stone and paint of a premium
/// board. All of it is pictures from `tools/art/ludo`.
enum LudoLook {
  classic,
  onyx,
  mughal,
  truck;

  /// The one that goes with [board].
  factory LudoLook.on(Board board) => switch (board.table) {
    null => classic,
    TableLook.onyx => onyx,
    TableLook.mughal => mughal,
    TableLook.truck => truck,
  };

  /// The empty board, with its shadow on the table.
  LookArt get board => LookArt.of(name, 'ludo');

  /// A piece of each corner in a row.
  LookArt get pieces => LookArt.of(name, 'ludo_pieces');

  /// Of any piece on any board.
  static LookArt get shadow => LookArt.of('classic', 'ludo_shadow');
}
