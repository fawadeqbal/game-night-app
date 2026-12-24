import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_game_render/src/snakes/pawn_stand.dart';
import 'package:material_ui/material_ui.dart';

const _side = 1000.0;

/// The base of a pawn that is alone on its square.
const _base = 61.5;

void main() {
  Future<void> show(
    WidgetTester tester,
    List<int> squares, {
    PawnWalk? walk,
    int? mine = 0,
  }) => tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(size: Size(_side, _side)),
      child: Theme(
        data: GameTheme.build(Board.classic, Brightness.light),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            // The frame is round the tiles.
            child: SizedBox.square(
              dimension: _side + 32,
              child: SnakesBoardView(
                level: SnakesLevel.hard,
                start: 'START',
                walk: walk,
                pawns: [
                  for (final (seat, square) in squares.indexed)
                    SnakesPawn(
                      seat: seat,
                      square: square,
                      color: GameAvatar.colors[seat],
                      isMine: seat == mine,
                      isOnTurn: seat == 0,
                      tag: mine == null ? 'P$seat' : null,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  /// The foot of the pawn on [seat] on the screen, and how big it is.
  (Offset, double) standing(WidgetTester tester, int seat) {
    final stand = tester
        .widgetList<PawnStand>(find.byType(PawnStand))
        .firstWhere((stand) => stand.pawn.seat == seat);
    final box = tester.renderObject<RenderBox>(find.byWidget(stand));
    final foot = Offset(box.size.width / 2, box.size.height * .9);
    return (box.localToGlobal(foot), stand.scale);
  }

  double apart(WidgetTester tester) =>
      (standing(tester, 0).$1 - standing(tester, 1).$1).distance;

  SnakesWalk walkOf(int from, int face) => SnakesWalk(
    SnakesRoll(
      move: SnakesMove(
        face: face,
        from: from,
        land: from + face,
        to: SnakesBoard.after(from + face, SnakesLevel.hard),
        isOver: false,
      ),
    ),
    SnakesLevel.hard,
  );

  testWidgets('two on one square stand side by side', (tester) async {
    for (final square in const [0, 45, 91]) {
      await show(tester, [square, square]);
      await tester.pump(const Duration(seconds: 1));
      final (_, size) = standing(tester, 0);
      expect(apart(tester), greaterThan(_base * size), reason: '$square');
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final (name, from, face, others) in const [
    ('onto a square with someone on it', 3, 2, 5),
    ('away from the start they share', 0, 4, 0),
    ('down a snake onto one', 94, 1, 72),
    ('up a ladder onto one', 1, 1, 23),
  ]) {
    testWidgets('a pawn goes $name and they never merge', (tester) async {
      final walk = walkOf(from, face);
      final time = AnimationController(vsync: tester);
      addTearDown(time.dispose);
      await show(tester, [from, others]);
      await tester.pump(const Duration(seconds: 1));
      var before = standing(tester, 0).$1;
      final other = standing(tester, 1).$1;

      // The walk begins and ends with everyone where they stood.
      await show(
        tester,
        [walk.move.to, others],
        walk: (seat: 0, walk: walk, time: time),
      );
      expect((standing(tester, 0).$1 - before).distance, lessThan(1));
      expect((standing(tester, 1).$1 - other).distance, lessThan(1));
      final length = walk.total.inMilliseconds;
      for (var at = 0; at <= length; at += 16) {
        time.value = at / length;
        await tester.pump();
        final now = standing(tester, 0).$1;
        expect((now - before).distance, lessThan(45), reason: '$at ms');
        before = now;
        final stage = walk.stageAt(walk.total * time.value);
        if (stage == SnakesStage.rolling && from == others ||
            stage == SnakesStage.done && walk.move.to == others) {
          final (_, size) = standing(tester, 0);
          expect(apart(tester), greaterThan(_base * size), reason: '$at ms');
        }
      }
      time.value = 1;
      await show(tester, [walk.move.to, others]);
      expect((standing(tester, 0).$1 - before).distance, lessThan(1));
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a phone that goes round shows one name to a square', (
    tester,
  ) async {
    await show(tester, [0, 0, 0, 8], mine: null);
    expect(find.text('P0'), findsOneWidget);
    expect(find.text('P1'), findsNothing);
    expect(find.text('P2'), findsNothing);
    expect(find.text('P3'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
