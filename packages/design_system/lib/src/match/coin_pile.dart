import 'package:gn_design_system/src/game/art_canvas.dart';
import 'package:material_ui/material_ui.dart';

/// A heap of coins that grows with the table (`coinPile`): one stack for the
/// small ones, a star for the big ones, and a crown on the biggest.
class CoinPile extends StatelessWidget {
  const CoinPile({required this.tier, this.width = 58, super.key});

  /// Where the table stands among all of them, from 0 to 12.
  final int tier;
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(
      width,
      width * _PilePainter.grid.height / _PilePainter.grid.width,
    ),
    painter: _PilePainter(tier),
  );
}

class _PilePainter extends CustomPainter {
  const _PilePainter(this.tier);

  final int tier;

  static const grid = Size(64, 58);

  static const _gold = Color(0xFFFFC94D);
  static const _edge = Color(0xFFB8862A);
  static const _crown = Color(0xFFFFE08A);
  static const _star = Color(0xEBFFFFFF);

  /// Where each stack stands and how many coins are in it.
  static const List<List<(double, int)>> _stacks = [
    [(32, 5)],
    [(22, 4), (42, 5)],
    [(14, 3), (32, 6), (50, 4)],
    [(10, 3), (26, 5), (42, 6), (56, 3)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / grid.width);
    if (tier >= 11) {
      canvas.area(_crownShape, _crown);
      canvas.stroke(_crownShape, _edge, 1.4);
    } else if (tier >= 7) {
      canvas.area(_starShape, _star);
    }
    for (final (x, coins) in _stacks[(tier ~/ 3).clamp(0, 3)]) {
      for (var i = 0; i < coins; i++) {
        final y = 50.0 - i * 5;
        canvas
          ..oval(x, y + 2, 9, 3.6, _edge)
          ..oval(x, y, 9, 3.6, _gold, edge: _edge, width: 1.2);
      }
    }
  }

  static const _crownShape = 'M24 12l5 5 3-8 3 8 5-5-2 11H26z';
  static const _starShape =
      'M32 6l2.2 5 5.3.4-4 3.4 1.3 5.2L32 17.2 27.2 20l1.3-5.2-4-3.4 5.3-.4z';

  @override
  bool shouldRepaint(_PilePainter old) => old.tier != tier;
}
