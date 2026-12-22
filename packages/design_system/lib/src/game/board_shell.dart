import 'package:gn_design_system/src/board/felt.dart';
import 'package:gn_design_system/src/color/board_palette.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/looks/table_look.dart';
import 'package:gn_design_system/src/looks/table_look_painter.dart';
import 'package:gn_design_system/src/tokens/shadows.dart';
import 'package:gn_design_system/src/widgets/baked_paint.dart';
import 'package:material_ui/material_ui.dart';

/// The two table shapes on the web.
enum BoardShellKind {
  /// `.gs.gf .felt`: the dice table in the game frame (8 px rim, 26 px
  /// corners, dashed line 10 px in).
  felt(
    rim: 8,
    radius: 26,
    inset: 70,
    insetAlpha: .5,
    dashInset: 10,
    dashRadius: 22,
    drop: (12, 30),
    padding: 12,
  ),

  /// `.table`: the board games' table (12 px rim, 28 px corners, dashed
  /// line 14 px in).
  table(
    rim: 12,
    radius: 28,
    inset: 60,
    insetAlpha: .45,
    dashInset: 14,
    dashRadius: 16,
    drop: (14, 30),
    padding: 0,
  );

  const BoardShellKind({
    required this.rim,
    required this.radius,
    required this.inset,
    required this.insetAlpha,
    required this.dashInset,
    required this.dashRadius,
    required this.drop,
    required this.padding,
  });

  final double rim;
  final double radius;

  /// The inner shadow's blur and darkness.
  final double inset;
  final double insetAlpha;

  /// Where the dashed line sits inside the felt, and its corners.
  final double dashInset;
  final double dashRadius;

  /// The drop shadow's y offset and blur (35% black).
  final (double, double) drop;
  final double padding;
}

/// A game table: a felt in a rim, with the web's inner shadow, dashed
/// line and drop shadow. On your turn ([myTurn]) it gets an accent ring.
/// Arcade's rim glows magenta.
class BoardShell extends StatelessWidget {
  const BoardShell({
    required this.child,
    this.kind = BoardShellKind.felt,
    this.myTurn = false,
    super.key,
  });

  final Widget child;
  final BoardShellKind kind;
  final bool myTurn;

  static const dash = Color(0x1FFFFFFF);
  static const arcadeGlow = Color(0x8CFF2BD6);
  static const _dropColor = Color(0x59000000);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final arcade = c.board == Board.arcade;
    final outer = BorderRadius.circular(kind.radius);
    final inner = BorderRadius.circular(kind.radius - kind.rim);
    // Bottom first, where CSS lists shadows top first. OutsideShadows also
    // grows the corners with the spread, as CSS does.
    return CustomPaint(
      painter: OutsideShadows(
        radius: kind.radius,
        shadows: [
          cssShadow(0, kind.drop.$1, kind.drop.$2, _dropColor),
          if (arcade) cssShadow(0, 0, 18, arcadeGlow),
          // `0 0 0 3px color-mix(in srgb, accent 60%, transparent)`. Arcade's
          // own shadow rule wins over `.felt.myturn` on the web, so Arcade
          // shows no ring; kept the same here.
          if (myTurn && !arcade)
            cssShadow(0, 0, 0, c.accent.withValues(alpha: .6), spread: 3),
        ],
      ),
      child: switch (c.board.table) {
        final look? => _look(context, look),
        null => DecoratedBox(
          decoration: BoxDecoration(color: c.rim, borderRadius: outer),
          child: Padding(
            padding: EdgeInsets.all(kind.rim),
            child: ClipRRect(
              borderRadius: inner,
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  Felt(
                    child: Padding(
                      padding: EdgeInsets.all(kind.padding),
                      child: child,
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: BakedPaint(
                        _ShellPainter(
                          kind: kind,
                          // Arcade's inner shadow is 60 px, 50% on both shapes.
                          inset: arcade ? 60 : kind.inset,
                          insetAlpha: arcade ? .5 : kind.insetAlpha,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      },
    );
  }

  /// A premium board's table, on which the child has as much room.
  Widget _look(BuildContext context, TableLook look) => Stack(
    fit: StackFit.passthrough,
    children: [
      Positioned.fill(
        child: ListenableBuilder(
          listenable: look.onTableArt,
          builder: (context, _) => BakedPaint(
            TableLookPainter(
              look,
              radius: kind.radius,
              isDark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ),
      ),
      Padding(padding: EdgeInsets.all(kind.rim + kind.padding), child: child),
    ],
  );
}

class _ShellPainter extends CustomPainter {
  const _ShellPainter({
    required this.kind,
    required this.inset,
    required this.insetAlpha,
  });

  final BoardShellKind kind;
  final double inset;
  final double insetAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(kind.radius - kind.rim),
    );
    paintInsetShadow(
      canvas,
      box,
      Offset.zero,
      inset,
      Color.fromRGBO(0, 0, 0, insetAlpha),
    );
    // `border: 2px dashed rgba(255,255,255,.12)`, 2 px wide dashes of
    // three widths, as Chrome draws them.
    final line = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(kind.dashInset + 1),
      Radius.circular(kind.dashRadius - 1),
    );
    final paint = Paint()
      ..color = BoardShell.dash
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in (Path()..addRRect(line)).computeMetrics()) {
      const on = 6.0;
      final count = (metric.length / (on * 2)).round();
      final step = metric.length / count;
      for (var i = 0; i < count; i++) {
        canvas.drawPath(metric.extractPath(i * step, i * step + on), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_ShellPainter old) =>
      old.kind != kind || old.inset != inset || old.insetAlpha != insetAlpha;
}
