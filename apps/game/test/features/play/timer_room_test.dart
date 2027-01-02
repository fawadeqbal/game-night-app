import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_cards.dart';
import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

/// A game with a limit on the time, with Ali on turn.
RoomSnapshot _game<S extends GameState, M>(
  GameEngine<S, M> engine,
  GameRules rules, {
  List<M> moves = const [],
}) {
  var state = engine.start(rules, 2);
  for (final move in moves) {
    state = engine.play(state, move).state;
  }
  return engine.write(
    state,
    RoomSnapshot(
      room: sampleRoom(
        code: 'MKEM2K',
        status: RoomStatus.playing,
        rules: rules,
      ).copyWith(round: 1),
      players: const [aliInRoom, saraInRoom],
    ),
  );
}

/// The same for a game where everyone holds cards.
RoomSnapshot _cards<S extends GameState, M>(
  CardEngine<S, M> engine,
  GameRules rules,
) => FakeCards(
  engine as CardEngine<GameState, Object?>,
  RoomSnapshot(
    room: sampleRoom(
      code: 'MKEM2K',
      status: RoomStatus.playing,
      rules: rules,
    ).copyWith(round: 1),
    players: cardPlayers(4),
  ),
).shown;

final _games = <String, RoomSnapshot>{
  'snakes': _game(const SnakesEngine(), const GameRules.snakes(timer: 15)),
  // With a re-roll for the last roll.
  'double six': _game(
    const DoubleSixEngine(),
    const GameRules.doubleSix(results: 10, timer: 15, rerolls: 1),
    moves: [
      for (var at = 0; at < 6; at++) [3, 4],
    ],
  ),
  'ludo': _game(const LudoEngine(), const GameRules.ludo(timer: 15)),
  'tic_tac_toe': _game(const TicTacToeEngine(), const GameRules.ticTacToe()),
  'archery': _game(const ArcheryEngine(), const GameRules.archery(timer: 15)),
  'kat': _game(const KatEngine(), const GameRules.kat(timer: 15)),
  'rung': _cards(const RungEngine(), const GameRules.rung(timer: 15)),
  'call_break': _cards(
    const CallBreakEngine(),
    const GameRules.callBreak(timer: 15),
  ),
  'bluff': _cards(const BluffEngine(), const GameRules.bluff(timer: 15)),
  'carrom': _game(const CarromEngine(), const GameRules.carrom(timer: 15)),
};

const _screens = <(String, Size, double)>[
  ('tall', Size(393, 873), 0),
  ('with a line at its foot', Size(393, 852), 34),
  ('short', Size(375, 667), 0),
  ('small', Size(360, 640), 0),
  ('tiny', Size(320, 568), 0),
];

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() => fakes = FakeServices(account: ali));

  for (final MapEntry(key: name, value: room) in _games.entries) {
    for (final (screen, size, foot) in _screens) {
      testWidgets('nothing lies over the time of $name ($screen)', (
        tester,
      ) async {
        fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
        fakes.rooms.current = room.copyWith(
          room: room.room.copyWith(
            turnDeadline: fakes.clock.now().add(const Duration(seconds: 11)),
          ),
        );
        Look.base.wear(tester, fakes);
        usePhone(tester, size);
        tester.view.padding = FakeViewPadding(
          bottom: foot * tester.view.devicePixelRatio,
        );
        addTearDown(tester.view.resetPadding);
        final app = await pumpApp(tester, fakes);
        app.navigation.open('/room/mkem2k');
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(seconds: 3));

        final clock = tester.getRect(find.byType(TurnClockEdge));
        // On the screen, and off the line at its foot.
        expect(clock.bottom, lessThan(size.height - math.max(2, foot - 14)));
        final others = {
          for (final type in const [
            StatusPill,
            GoalPill,
            RerollButton,
            RollDots,
            BarFigure,
          ])
            for (final one in find.byType(type).evaluate())
              '$type': tester.getRect(find.byWidget(one.widget)),
          for (final one
              in find
                  .descendant(
                    of: find.byType(GameHud),
                    matching: find.byType(GameBarButton),
                  )
                  .evaluate())
            'button': tester
                .getRect(find.byWidget(one.widget))
                // It can be touched past what is drawn.
                .deflate(4),
          if (find.text('Slide to place · drag on the board to aim')
              case final hint when hint.evaluate().isNotEmpty)
            'hint': tester.getRect(hint),
        };
        expect(
          others,
          contains(name == 'double six' ? 'RerollButton' : 'BarFigure'),
        );
        for (final MapEntry(key: other, value: box) in others.entries) {
          expect(
            clock.overlaps(box),
            isFalse,
            reason: '$other $box lies over $clock',
          );
        }

        // The ring round a face is as free.
        for (final ring in find.byType(SeatRing).evaluate()) {
          for (final mark in find.byType(SeatMark).evaluate()) {
            expect(
              tester
                  .getRect(find.byWidget(ring.widget))
                  .overlaps(tester.getRect(find.byWidget(mark.widget))),
              isFalse,
            );
          }
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
