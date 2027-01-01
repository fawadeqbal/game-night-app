import 'package:flutter_test/flutter_test.dart';
import 'package:gn_game_render/gn_game_render.dart';

void main() {
  TicTacToeFilm film(String board, int cell) =>
      TicTacToeFilm(position: TicTacToePosition.fromText(board), cell: cell);

  test('a mark is drawn, and then the board is free', () {
    final mark = film('000010000', 4);
    expect(mark.at(Duration.zero), (mark: 0.0, row: 0.0));
    expect(mark.at(mark.landing), (mark: 1.0, row: 0.0));
    expect(mark.total, lessThan(const Duration(milliseconds: 600)));
  });

  test('three in a row are struck after the last of them', () {
    final win = film('111220000', 2);
    expect(win.landing, greaterThan(film('110220000', 1).landing));
    expect(win.at(film('000010000', 4).landing), (mark: 1.0, row: 0.0));
    expect(win.at(win.landing), (mark: 1.0, row: 1.0));
    expect(win.total - win.landing, greaterThan(const Duration(seconds: 1)));
  });

  test('a draw stays long enough to read', () {
    final draw = film('121122211', 3);
    expect(draw.at(draw.total).row, 0);
    expect(draw.total - draw.landing, greaterThan(const Duration(seconds: 1)));
  });
}
