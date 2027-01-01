import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';

import '../support/fake_services.dart';
import '../support/looks.dart';
import '../support/pump_app.dart';
import '../support/samples.dart';
import '../support/saved_games.dart';

const _out = String.fromEnvironment('OUT');
const _engine = TicTacToeEngine();

RoomSnapshot _game(List<int> cells, {int stake = 0}) {
  return _engine.write(
    cells.fold(
      _engine.start(const TicTacToeRules(), 2),
      (state, cell) => _engine.play(state, TicTacToeMove(cell)).state,
    ),
    RoomSnapshot(
      room: sampleRoom(
        name: 'Friday night',
        status: RoomStatus.playing,
        rules: const GameRules.ticTacToe(),
        stake: stake,
      ).copyWith(round: 1, pot: stake * 2),
      players: const [aliInRoom, saraInRoom],
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadFonts();
    await loadAllLookArt();
  });
  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
    final ttt = withTicTacToe.games[GameKind.ticTacToe]!;
    fakes.config.kept.value = AppConfig(
      games: {
        GameKind.ticTacToe: ttt,
        GameKind.ludo: ttt.copyWith(
          quickRules: const GameRules.ludo(),
          rankedRules: const GameRules.ludo(),
        ),
      },
    );
  });

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var at = 0; at < ms; at += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await shoot(tester, '$_out/$name.png');
  }

  Future<void> mark(WidgetTester tester, int cell) async {
    final box = tester.getRect(find.byType(TicTacToeBoardView));
    final side = box.width / 3;
    await tester.tapAt(
      box.topLeft + Offset((cell % 3 + .5) * side, (cell ~/ 3 + .5) * side),
    );
    await tester.pump();
    await tester.pump();
  }

  for (final (name, look, locale) in const [
    ('', Look.base, Locale('en')),
    ('small_', Look.small, Locale('en')),
    ('dark_', Look.dark, Locale('en')),
    ('ur_', Look.base, Locale('ur')),
  ]) {
    Future<TestApp> start(WidgetTester tester) {
      look.wear(tester, fakes);
      return pumpApp(tester, fakes, locale: locale, chance: Random(3));
    }

    testWidgets('${name}deck', (tester) async {
      final app = await start(tester);
      for (final path in ['play', 'cpu', 'quick', 'offline', 'new']) {
        await app.open('/$path');
        for (var i = 0; i < 5 && path != 'play'; i++) {
          final deck = find.byType(CardDeck);
          if (deck.evaluate().isEmpty) break;
          await tester.fling(
            deck,
            Offset(locale.languageCode == 'ur' ? 300 : -300, 0),
            800,
          );
          await tester.pumpAndSettle();
        }
        await shot(tester, '${name}pick_$path');
        app.navigation.open('/');
        await tester.pumpAndSettle();
      }
      for (final path in ['cpu', 'quick', 'offline', 'new']) {
        await app.open('/$path/tic_tac_toe');
        await shot(tester, '${name}set_$path');
        app.navigation.open('/');
        await tester.pumpAndSettle();
      }
    });

    testWidgets('${name}lobby', (tester) async {
      fakes.rooms.current = sampleLobby(
        rules: const GameRules.ticTacToe(),
        players: const [aliInRoom, saraInRoom],
      );
      fakes.rooms.current = fakes.rooms.current!.copyWith(
        room: fakes.rooms.current!.room.copyWith(maxPlayers: 2),
      );
      final app = await start(tester);
      await app.open('/room/mkem2k');
      await shot(tester, '${name}lobby');
    });

    testWidgets('${name}steps', (tester) async {
      fakes.rooms.current = _game([]);
      fakes.rooms.current = fakes.rooms.current!.copyWith(
        room: fakes.rooms.current!.room.copyWith(
          loadUntil: DateTime(2026, 12, 23),
        ),
      );
      final app = await start(tester);
      app.navigation.open('/room/abc234');
      await wait(tester, 500);
      await shot(tester, '${name}step1');
      await wait(tester, 2500);
      await shot(tester, '${name}step2');
      await wait(tester, 3000);
      await shot(tester, '${name}step3');
      await wait(tester, 3000);
    });

    testWidgets('${name}play', (tester) async {
      fakes.rooms.current = _game([]);
      final app = await start(tester);
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      app.navigation.open('/room/abc234');
      await wait(tester, 900);
      await shot(tester, '${name}play_0_call');
      await wait(tester, 2500);
      await shot(tester, '${name}play_1_start');
      await mark(tester, 4);
      await wait(tester, 200);
      await shot(tester, '${name}play_2_drawing');
      await wait(tester, 900);
      await fakes.moves.theirMark(0);
      await wait(tester, 900);
      await shot(tester, '${name}play_3_turn');
      await mark(tester, 2);
      await wait(tester, 900);
      await fakes.moves.theirMark(1);
      await wait(tester, 900);
      await mark(tester, 6);
      await wait(tester, 600);
      await shot(tester, '${name}win_1_strike');
      await wait(tester, 700);
      await shot(tester, '${name}win_2');
      await wait(tester, 5000);
      await shot(tester, '${name}win_3_result');
      await wait(tester, 3000);
    });

    Future<void> pot(WidgetTester tester, List<String> names, int each) async {
      fakes.room.tell(
        RoomUpdate.happened(
          RoomEvent(
            id: 900,
            kind: 'pot',
            round: 1,
            at: DateTime(2026, 12, 22),
            data: {'pot': 200, 'each': each, 'names': names},
          ),
        ),
      );
      await tester.pump();
    }

    for (final (kind, cells, last) in const [
      ('win', [4, 0, 2, 1], 6),
      ('draw', [0, 4, 8, 1, 7, 6, 2, 5], 3),
    ]) {
      testWidgets('${name}coin $kind', (tester) async {
        fakes.progress.kept.value = sampleProgress(coins: 12380, gems: 36);
        fakes.rooms.current = _game(cells, stake: 100);
        final app = await start(tester);
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
        app.navigation.open('/room/abc234');
        await wait(tester, 3000);
        await shot(tester, '${name}coin_${kind}_0');
        fakes.progress.kept.value = sampleProgress(
          coins: 12380 + (kind == 'win' ? 225 : 110),
          gems: 36,
        );
        await mark(tester, last);
        await wait(tester, 1200);
        await pot(
          tester,
          kind == 'win' ? const ['Ali'] : const ['Ali', 'Sara'],
          kind == 'win' ? 200 : 100,
        );
        await wait(tester, 3000);
        await shot(tester, '${name}coin_${kind}_1_result');
        await wait(tester, 3000);
        await shot(tester, '${name}coin_${kind}_2_moment');
        await wait(tester, 4000);
      });
    }

    testWidgets('${name}coin room', (tester) async {
      fakes.rooms.current = sampleLobby(
        rules: const GameRules.ticTacToe(),
        players: const [aliInRoom, saraInRoom],
        stake: 100,
      );
      fakes.rooms.current = fakes.rooms.current!.copyWith(
        room: fakes.rooms.current!.room.copyWith(maxPlayers: 2),
      );
      final app = await start(tester);
      await app.open('/room/mkem2k');
      await tester.drag(find.text('MKEM2K'), const Offset(0, -500));
      await tester.pumpAndSettle();
      await shot(tester, '${name}coin_lobby');
    });

    testWidgets('${name}draw', (tester) async {
      fakes.rooms.current = _game([0, 4, 8, 1, 7, 6, 2, 5]);
      final app = await start(tester);
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      app.navigation.open('/room/abc234');
      await wait(tester, 3000);
      await mark(tester, 3);
      await wait(tester, 1000);
      await shot(tester, '${name}draw_1');
      await wait(tester, 5000);
      await shot(tester, '${name}draw_2_result');
      await wait(tester, 3000);
    });

    testWidgets('${name}more', (tester) async {
      final record = webGame(GameKind.ticTacToe);
      fakes.history.record = record;
      final app = await start(tester);
      await app.open('/game/a-game');
      await shot(tester, '${name}card_win');
      fakes.history.record = record.copyWith(
        players: [
          for (final one in record.players) one.copyWith(rank: 2, score: 1),
        ],
      );
      app.navigation.open('/');
      await tester.pumpAndSettle();
      await app.open('/game/a-draw');
      await shot(tester, '${name}card_draw');
    });
  }
}
