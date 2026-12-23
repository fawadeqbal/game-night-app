import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/game/art_canvas.dart';
import 'package:gn_design_system/src/icons/game_icon.dart';

const _white = Color(0xFFFFFFFF);

/// A small Ludo board with two pieces, for where the game is named. [ground]
/// is the shadow under it.
void paintLudoArt(Canvas canvas, {required Color ground}) {
  const colors = [
    Color(0xFFFFB705),
    Color(0xFF1168C4),
    Color(0xFF0C8A47),
    Color(0xFFCF1A30),
  ];
  const cream = Color(0xFFF6E7C6);
  const line = Color(0x4D5A3A1A);
  canvas
    ..oval(75, 102, 60, 6, ground)
    ..placed(at: const Offset(29, 6), () {
      canvas
        ..box(0, 0, 92, 92, const Color(0xFF5A2D12), radius: 9)
        ..box(6, 6, 80, 80, cream, radius: 3);
      for (final (at, color) in colors.indexed) {
        final (x, y) = (6 + (at % 2) * 48.0, 6 + (at ~/ 2) * 48.0);
        canvas
          ..box(x, y, 32, 32, color, radius: 3)
          ..disc(x + 16, y + 16, 11.5, cream);
        for (final (dx, dy) in [(11, 11), (21, 11), (11, 21), (21, 21)]) {
          canvas.disc(x + dx, y + dy, 3.4, color);
        }
      }
      canvas
        ..box(43.4, 11.3, 5.3, 26.7, colors[1])
        ..box(43.4, 54, 5.3, 26.7, colors[2])
        ..box(11.3, 43.4, 26.7, 5.3, colors[0])
        ..box(54, 43.4, 26.7, 5.3, colors[3]);
      for (var at = 0; at <= 6; at++) {
        final way = at * 5.33;
        canvas.stroke(
          'M38 ${6 + way}h16M38 ${54 + way}h16'
          'M${6 + way} 38v16M${54 + way} 38v16',
          line,
          .7,
        );
      }
      for (final (path, color) in [
        ('M38 38L46 46L38 54Z', colors[0]),
        ('M38 38L46 46L54 38Z', colors[1]),
        ('M38 54L46 46L54 54Z', colors[2]),
        ('M54 38L46 46L54 54Z', colors[3]),
      ]) {
        canvas.drawPath(svgPath(path), Paint()..color = color);
      }
      for (final (x, y, color) in [
        (30.0, 47.0, colors[2]),
        (62.0, 41.0, colors[1]),
      ]) {
        canvas
          ..oval(x + 2, y + 7, 7, 3, ground)
          ..disc(x, y + 5, 6, color, edge: _white)
          ..disc(x, y - 3, 4.4, color, edge: _white);
      }
    });
}
