import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

void main() {
  test('nothing changes for whoever picks no colour', () {
    expect(LogoColor.standard, LogoColor.red);
    expect(LogoColor.red.word, GameColors.gold);
    expect(LogoColor.red.moon, const Color(0xFFFFD35C));
    expect(LogoColor.red.dot, const Color(0xFFC8283D));
  });

  // 3 to 1 is what large text and pictures need.
  for (final color in LogoColor.values) {
    test('${color.name} can be read on every board, light and dark', () {
      for (final board in Board.values) {
        for (final mode in Brightness.values) {
          final c = GameColors.resolve(board, mode);
          for (final felt in [c.felt, c.felt2]) {
            for (final part in [color.moon, color.word]) {
              expect(
                _contrast(part, felt),
                greaterThanOrEqualTo(3),
                reason: '${board.name} ${mode.name}',
              );
            }
          }
        }
      }
      expect(
        _contrast(color.dot, GameColors.die),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
}
