import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/local/local_table.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

/// Dice that land on what the test says, in turn, and then on ones.
class _Dice implements Random {
  _Dice([List<int> faces = const []]) : _faces = [...faces];

  final List<int> _faces;

  @override
  int nextInt(int max) =>
      max == 6 ? (_faces.isEmpty ? 0 : _faces.removeAt(0) - 1) : 0;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

void main() {
  setUpAll(() async {
    await loadFonts();
    await BoardGrain.carrom.load();
  });

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
  });

  Future<TestApp> open(
    WidgetTester tester,
    String location, {
    Look look = Look.base,
    List<int> dice = const [],
  }) async {
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, chance: _Dice(dice));
    await app.open(location);
    return app;
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final finder = find.text(text).last;
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// A throw, and what it takes to see it land. The computer's too.
  Future<void> watch(WidgetTester tester) async {
    for (var at = 0; at < 8; at++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> roll(WidgetTester tester) async {
    await tester.tap(find.byType(RollButton));
    await watch(tester);
  }

  String? lineOf(WidgetTester tester, String name) => tester
      .widgetList<PlayerSeat>(find.byType(PlayerSeat))
      .firstWhere((seat) => seat.info.name == name)
      .info
      .line;

  /// One roll each.
  Future<void> shorten(WidgetTester tester) async {
    await tap(tester, 'Customize');
    await tap(tester, '1');
    await tap(tester, 'Save rules');
  }

  group('looks like the web', () {
    for (final look in Look.values) {
      testWidgets('choosing a game (${look.name})', (tester) async {
        await open(tester, '/cpu', look: look);
        await look.check(tester, 'modes/cpu-pick', within: .3);
      });

      testWidgets('setting it up (${look.name})', (tester) async {
        await open(tester, '/cpu/double_six', look: look);
        await look.check(tester, 'modes/cpu-setup-double_six', within: .4);
      });

      testWidgets('the game (${look.name})', (tester) async {
        await open(tester, '/cpu/double_six', look: look);
        await tap(tester, 'START PRACTICE');
        await tester.pump(const Duration(seconds: 3));
        await look.check(tester, 'modes/cpu-game-double_six', within: .3);
      });

      testWidgets('one phone (${look.name})', (tester) async {
        await open(tester, '/offline', look: look);
        // Ours has one more row, to play on everyone's own phone. On a small
        // phone it moves nearly everything down.
        final within = look == Look.small ? .57 : .42;
        await look.check(tester, 'modes/offline-setup', within: within);
      });
    }
  });

  testWidgets('a whole game against the computer', (tester) async {
    final app = await open(tester, '/cpu', dice: [5, 4, 2, 1]);
    await tap(tester, 'NEXT');
    expect(app.path.last, '/cpu/double_six');
    await shorten(tester);
    await tap(tester, 'START PRACTICE');
    expect(find.textContaining('Practice vs computer'), findsOneWidget);
    expect(find.text('Your turn'), findsOneWidget);

    await roll(tester);
    // Then the computer rolls by itself, and it is over.
    await watch(tester);
    expect(find.text('Victory!'), findsOneWidget);
    expect(find.text('Top score of 9.'), findsOneWidget);
    expect(find.text('1 computer player'), findsOneWidget);

    await tap(tester, 'REMATCH');
    expect(find.text('Your turn'), findsOneWidget);
    expect(app.path.last, '/cpu/play');
  });

  testWidgets('a tap while the computer plays does nothing', (tester) async {
    await open(tester, '/cpu/double_six', dice: [5, 4, 2, 1]);
    await shorten(tester);
    await tap(tester, 'START PRACTICE');
    await tester.tap(find.byType(RollButton));
    await tester.pump();
    await tester.tap(find.byType(RollButton), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 2600));
    expect(find.byType(RollButton), findsNothing);
    await tester.tap(find.byType(DiceStage), warnIfMissed: false);
    await watch(tester);
    await watch(tester);
    expect(find.text('Top score of 9.'), findsOneWidget);
  });

  testWidgets('gives up while the computer thinks', (tester) async {
    await open(tester, '/cpu/kat');
    await tester.tap(find.byType(DockButton).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));
    final board = find.byType(KatBoardView);
    await tester.tapAt(tester.getRect(board).center.translate(0, -100));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tapAt(tester.getTopLeft(board) + const Offset(36, 36));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is GameBarButton && widget.label == 'End the game',
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    // The computer never agrees to a draw.
    expect(find.text('Offer a draw'), findsNothing);
    await tester.tap(find.text('Resign'));
    await tester.pump();
    await tester.tap(find.text('Tap again to resign'));
    await watch(tester);
    expect(find.textContaining('You resigned.'), findsOneWidget);
    expect(find.text('Victory!'), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('the computer lines up its shot and shoots', (tester) async {
    await open(tester, '/cpu/carrom');
    await tester.tap(find.byType(DockButton).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));
    final board = find.byType(CarromBoardView);
    CarromBoardView view() => tester.widget(board);
    // Too soft to pocket anything.
    tester.widget<CarromPowerBar>(find.byType(CarromPowerBar)).onRelease!(.2);
    await watch(tester);
    for (var at = 0; at < 100 && view().showing == null; at++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(view().showing!.film.hasLead, isTrue);
    // Then it is the player's turn again.
    for (var at = 0; at < 20 && view().onTouch == null; at++) {
      await watch(tester);
    }
    expect(view().onTouch, isNotNull);
  });

  testWidgets('the carrom board turns to whoever shoots', (tester) async {
    await open(tester, '/offline/carrom');
    await tester.tap(find.byType(DockButton).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 3));
    CarromBoardView view() => tester.widget(find.byType(CarromBoardView));
    expect(view().side, 0);
    tester.widget<CarromPowerBar>(find.byType(CarromPowerBar)).onRelease!(.2);
    await watch(tester);
    expect(view().side, 2);
    expect(view().onTouch, isNotNull);
  });

  testWidgets('three friends pass the phone round', (tester) async {
    await open(tester, '/offline/double_six', dice: [1, 2, 5, 5, 3, 3]);
    await tap(tester, '3');
    expect(find.byType(GameField), findsNWidgets(3));
    await tester.enterText(find.byType(TextField).at(1), 'Sara');
    await tester.enterText(find.byType(TextField).at(2), '  ');
    await shorten(tester);
    await tap(tester, 'START GAME');
    // Everyone by name, so it is clear who gets the phone.
    expect(find.text('You'), findsNothing);
    expect(find.text("Ali's turn"), findsOneWidget);
    await roll(tester);
    expect(find.text("Sara's turn"), findsWidgets);
    await roll(tester);
    expect(find.text("Player 3's turn"), findsWidgets);
    await roll(tester);
    expect(find.text('Sara wins!'), findsOneWidget);
    expect(find.text('3 players, one phone'), findsOneWidget);
    expect(find.byType(Confetti), findsOneWidget);
  });

  testWidgets('four friends share the phone in two teams', (tester) async {
    await open(tester, '/offline/carrom');
    await tap(tester, 'Customize');
    await tap(tester, 'Doubles · 4');
    await tap(tester, 'Save rules');
    expect(find.text('Team 1'), findsOneWidget);
    expect(find.text('Team 2'), findsOneWidget);
    // Read as they are laid out: partners together.
    expect(
      [
        for (final row in tester.widgetList<NumberedRow>(
          find.byType(NumberedRow),
        ))
          row.number,
      ],
      [1, 3, 2, 4],
    );
  });

  testWidgets('needs no account and no connection', (tester) async {
    fakes = FakeServices();
    fakes.connectivity.online.value = false;
    final app = await open(tester, '/offline');
    await tap(tester, 'NEXT');
    expect(find.text('Player 1'), findsOneWidget);
    await tap(tester, 'START GAME');
    expect(app.path.last, '/offline/play');
    expect(find.text("Player 1's turn"), findsWidgets);
    await roll(tester);
  });

  testWidgets('the rules leave out what needs a server', (tester) async {
    await open(tester, '/cpu/double_six');
    expect(find.textContaining('timer'), findsNothing);
    await tap(tester, 'Customize');
    expect(find.text('Results each'), findsNothing);
    expect(find.text('Re-rolls'), findsNothing);
    expect(find.text('Off'), findsNothing);
  });

  testWidgets('a game that is left waits, also when the app was closed', (
    tester,
  ) async {
    final app = await open(tester, '/cpu/double_six', dice: [5, 4, 2, 1]);
    await tap(tester, 'START PRACTICE');
    // Nothing was played, so there is nothing to keep.
    await app.back();
    expect(app.path.last, '/cpu/double_six');
    expect(find.text('Carry on'), findsNothing);

    await tap(tester, 'START PRACTICE');
    await roll(tester);
    expect(lineOf(tester, 'You'), '9');
    await app.back();
    await tap(tester, 'Keep playing');
    expect(app.path.last, '/cpu/play');
    await app.back();
    await tap(tester, 'Save and leave');
    expect(app.path, ['/']);
    expect(find.textContaining('Your game is saved'), findsOne);
    await app.open('/cpu');
    expect(find.textContaining('Not finished · Ali and'), findsOne);

    // Another day.
    await tester.pumpWidget(const SizedBox());
    final next = FakeServices(account: ali)
      ..settings.values.addAll(fakes.settings.values);
    fakes = next;
    final again = await open(tester, '/cpu', dice: [6, 5]);
    await tap(tester, 'Carry on');
    await watch(tester);
    expect(again.path.last, '/cpu/play');
    expect(lineOf(tester, 'You'), '9');
    await roll(tester);
    expect(lineOf(tester, 'You'), '20');
  });

  for (final (game, die) in [
    ('double_six', RollButton),
    ('snakes', DieButton),
  ]) {
    testWidgets('$game can be ended for good, whoever is on turn', (
      tester,
    ) async {
      final app = await open(tester, '/cpu/$game', dice: [5, 4]);
      await tap(tester, 'START PRACTICE');
      await tester.tap(find.byType(die));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.tap(find.bySemanticsLabel('Settings').first);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Leave game'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('End the game'));
      await tester.pump();
      await tester.tap(find.text('Tap again to end it'));
      await watch(tester);
      await watch(tester);

      expect(app.path, ['/']);
      expect(
        fakes.settings.values.keys.where((name) => name.startsWith('local_')),
        isEmpty,
      );
      await app.open('/cpu');
      expect(find.text('Carry on'), findsNothing);
    });
  }

  testWidgets('a computer whose turn it was goes on by itself', (tester) async {
    final app = await open(tester, '/cpu/double_six', dice: [5, 4]);
    await shorten(tester);
    await tap(tester, 'START PRACTICE');
    await tester.tap(find.byType(RollButton));
    await tester.pump(const Duration(seconds: 1));
    // While the dice still lie there.
    await app.back();
    await tap(tester, 'Save and leave');
    await app.open('/cpu');
    await tap(tester, 'Carry on');
    await watch(tester);
    await watch(tester);
    expect(find.text('REMATCH'), findsOne);
    // And a game that is over is not kept.
    await app.back();
    expect(find.text('Carry on'), findsNothing);
    expect(
      fakes.settings.values.keys.where((name) => name.startsWith('local_game')),
      isEmpty,
    );
  });

  testWidgets('chooses how good the computer is', (tester) async {
    await open(tester, '/cpu/double_six');
    expect(find.text('How good is the computer?'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await open(tester, '/cpu/kat');
    await tap(tester, 'Hard');
    await tap(tester, 'START PRACTICE');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(KatBoardView)),
    );
    expect(container.read(localTableProvider)!.level, BotLevel.hard);
  });

  testWidgets('without a table the address asks for a game', (tester) async {
    await open(tester, '/cpu/play');
    expect(find.text('Pick a game to practise'), findsOneWidget);
  });
}
