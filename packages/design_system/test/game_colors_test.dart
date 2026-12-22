import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Colours Chrome paints for css/theme.css (tools/tokens/extract_colors.py).
Map<String, Map<String, int>> _web() {
  final json = jsonDecode(
    File('test/fixtures/web_colors.json').readAsStringSync(),
  ) as Map<String, Object?>;
  return {
    for (final MapEntry(:key, :value)
        in (json['colors']! as Map<String, Object?>).entries)
      key: {
        for (final MapEntry(key: token, value: hex)
            in (value! as Map<String, Object?>).entries)
          token: int.parse((hex! as String).substring(1), radix: 16),
      },
  };
}

/// The premium boards are only in this app.
final _boards = Board.values.where((board) => board.table == null);

Map<String, int> _flutter(Board board, GameColors c) => {
  'felt': c.felt.toARGB32(),
  'felt2': c.felt2.toARGB32(),
  'rim': c.rim.toARGB32(),
  'tint': c.tint.toARGB32(),
  'card': c.card.toARGB32(),
  'soft': c.soft.toARGB32(),
  'line': c.line.toARGB32(),
  'ink': c.ink.toARGB32(),
  'muted': c.muted.toARGB32(),
  'shade': c.shade.toARGB32(),
  'trophy': c.trophy.toARGB32(),
  'trophy-hi': c.trophyHi.toARGB32(),
  'accent': c.accent.toARGB32(),
  'accent-ink': c.accentInk.toARGB32(),
  'accent-text': c.accentText.toARGB32(),
  'accent-soft': c.accentSoft.toARGB32(),
  'bad': c.bad.toARGB32(),
  'gold': GameColors.gold.toARGB32(),
  'gold-ink': GameColors.goldInk.toARGB32(),
  'gold-edge': GameColors.goldEdge.toARGB32(),
  'on-felt': GameColors.onFelt.toARGB32(),
  'die': GameColors.die.toARGB32(),
  'pip': GameColors.pip.toARGB32(),
  for (final (i, tile) in board.snakes.tiles.indexed) 'sk$i': tile.toARGB32(),
};

int _gap(int a, int b) => [
  for (final shift in [0, 8, 16, 24])
    (((a >> shift) & 0xFF) - ((b >> shift) & 0xFF)).abs(),
].reduce((x, y) => x > y ? x : y);

String _hex(int v) => '#${v.toRadixString(16).padLeft(8, '0')}';

void main() {
  final web = _web();

  test('the fixture covers all 12 boards in both modes', () {
    expect(web.length, _boards.length * 2);
  });

  for (final board in _boards) {
    for (final mode in Brightness.values) {
      final key = '${board.name}/${mode.name}';
      test('$key matches the web, token by token', () {
        final mine = _flutter(board, GameColors.resolve(board, mode));
        final off = <String>[
          for (final MapEntry(key: token, value: want) in web[key]!.entries)
            if (_gap(mine[token]!, want) > 0)
              '$token: ${_hex(mine[token]!)} != web ${_hex(want)}',
        ];
        expect(off, isEmpty);
      });
    }
  }

  test('mixing is in OKLab, not an sRGB blend', () {
    // Half red, half blue: sRGB gives #800080; OKLab gives a brighter violet.
    final mid = mixOklab(const Color(0xFFFF0000), const Color(0xFF0000FF), .5);
    expect(mid.toARGB32(), isNot(0xFF800080));
  });

  test('unknown board ids fall back to classic', () {
    expect(Board.fromId('nope'), Board.classic);
    expect(Board.fromId('arcade'), Board.arcade);
  });

  test('lerp lands on each end', () {
    final a = GameColors.resolve(Board.classic, Brightness.light);
    final b = GameColors.resolve(Board.ocean, Brightness.dark);
    expect(a.lerp(b, 1).card, b.card);
    expect(a.lerp(b, 0).card, a.card);
  });
}
