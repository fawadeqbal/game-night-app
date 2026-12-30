import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';

/// The colour of a player's pieces, as everything that says whose turn it is
/// wears it: the die, the clock, and the edges of the board and of their card.
@immutable
final class TurnColor {
  const TurnColor(this.color)
    : ink = GameColors.pip,
      light = color,
      rim = null,
      isPlain = false;

  const TurnColor._(
    this.color, {
    required this.ink,
    required this.light,
    this.rim,
  }) : isPlain = true;

  /// Of who plays with the white pieces.
  static const white = TurnColor._(
    Color(0xFFFFF3D6),
    ink: GameColors.pip,
    light: Color(0xFFFFF3D6),
  );

  /// Of who plays with the black ones. Black can't be seen on a dark table, so
  /// a silver line goes along it, and what shines is silver.
  static const black = TurnColor._(
    Color(0xFF17131A),
    ink: GameColors.onFelt,
    light: Color(0xFFAEB6C6),
    rim: Color(0xFFC9D0DC),
  );

  final Color color;

  /// Text on it.
  final Color ink;

  /// For what glows, and for text on the table.
  final Color light;

  /// The line along [color] where that is too dark to be seen.
  final Color? rim;

  /// Black or white: it says which pieces, and not who.
  final bool isPlain;

  static const double _edge = 3;
  static const double _rimWidth = 1.5;

  /// The line that goes along something with a border of [color].
  List<BoxShadow> get along => [
    if (rim case final rim?) cssShadow(0, 0, 0, rim, spread: _rimWidth),
  ];

  /// Round a board, outside of it. It shines for the player of this phone.
  List<BoxShadow> _round({required bool isMine}) => [
    if (isMine) cssShadow(0, 0, 16, light.withValues(alpha: .6), spread: 4),
    if (rim case final rim?) cssShadow(0, 0, 0, rim, spread: _edge + _rimWidth),
    cssShadow(0, 0, 0, color, spread: _edge),
  ];

  @override
  bool operator ==(Object other) =>
      other is TurnColor && other.color == color && other.light == light;

  @override
  int get hashCode => Object.hash(color, light);
}

/// Whose turn it is, for everything under it.
class TurnTint extends InheritedWidget {
  const TurnTint({
    required this.turn,
    required super.child,
    this.isOver = false,
    super.key,
  });

  /// Null before anyone has played.
  final TurnColor? turn;

  /// Nobody is on turn any more. The dice stay as they are.
  final bool isOver;

  static TurnColor? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TurnTint>()?.turn;

  /// The edge round the board while someone is on turn, bottom first. Without
  /// players it is in the accent colour when [isMine].
  static List<BoxShadow> edgeOf(BuildContext context, {required bool isMine}) {
    final tint = context.dependOnInheritedWidgetOfExactType<TurnTint>();
    if (tint?.isOver ?? false) return const [];
    if (tint?.turn case final turn?) return turn._round(isMine: isMine);
    final accent = GameColors.of(context).accent;
    return [
      if (isMine) cssShadow(0, 0, 0, accent.withValues(alpha: .6), spread: 3),
    ];
  }

  @override
  bool updateShouldNotify(TurnTint old) =>
      old.turn != turn || old.isOver != isOver;
}
