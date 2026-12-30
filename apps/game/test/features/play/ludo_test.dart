import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/local/local_session.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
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
  _Dice(List<int> faces) : _faces = [...faces];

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
  setUpAll(loadFonts);

  /// A game on one phone, against the computer when [computer] is true.
  Future<void> begin(
    WidgetTester tester, {
    List<int> dice = const [],
    Look look = Look.base,
    bool computer = false,
    bool teams = false,
  }) async {
    final fakes = FakeServices(account: ali);
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, chance: _Dice(dice));
    await app.open('/${computer ? 'cpu' : 'offline'}/ludo');
    if (teams) {
      await tester.tap(find.text('Teams'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byType(DockButton).last);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  LudoState stateOf(WidgetTester tester) {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GameFrame)),
    );
    return const LudoEngine().read(container.read(localPlayProvider).snapshot);
  }

  Future<void> watch(WidgetTester tester, [int halves = 6]) async {
    for (var at = 0; at < halves; at++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> roll(WidgetTester tester) async {
    await tester.tap(find.byType(DieButton));
    await watch(tester);
  }

  Finder said(String text) => find.textContaining(text, findRichText: true);

  testWidgets('a six and a tap bring a piece out, and it is your roll again', (
    tester,
  ) async {
    await begin(tester, dice: [6, 6]);
    await roll(tester);
    // All four stand in the yard, so it doesn't matter which one comes out.
    expect(stateOf(tester).seats.first.pieces, [0, -1, -1, -1]);
    expect(stateOf(tester).turn, 0);

    await roll(tester);
    expect(stateOf(tester).die, 6);
    expect(stateOf(tester).choices, [0, 1, 2, 3]);
    expect(said('tap a piece'), findsOne);

    // The piece on the board, by what a screen reader calls it.
    await tester.tap(find.bySemanticsLabel(RegExp('Piece 1, 56 squares')));
    await watch(tester);
    expect(stateOf(tester).seats.first.pieces, [6, -1, -1, -1]);
  });

  testWidgets('a roll nobody can use passes the phone on', (tester) async {
    await begin(tester, dice: [3]);
    await tester.tap(find.byType(DieButton));
    await tester.pump(const Duration(milliseconds: 700));
    for (var at = 0; at < 10; at++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(said('no piece can go'), findsOne);
    await watch(tester);
    expect(stateOf(tester).turn, 1);
  });

  testWidgets('the only piece that can go does so by itself', (tester) async {
    await begin(tester, dice: [6, 4]);
    await roll(tester);
    await roll(tester);
    expect(stateOf(tester).seats.first.pieces.first, 4);
    expect(stateOf(tester).turn, 1);
  });

  testWidgets('teams take four, with your partner across the board', (
    tester,
  ) async {
    await begin(tester, computer: true, teams: true);
    final state = stateOf(tester);
    expect(state.seats, hasLength(4));
    expect(state.partnerOf(state.seats.first)!.corner, 2);
    expect(find.byType(CornerSeat), findsNWidgets(4));
    expect(find.text('Partner'), findsOne);
    expect(find.text('Your team'), findsOne);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('everything fits on a small phone', (tester) async {
    await begin(tester, look: Look.small, teams: true);
    expect(tester.takeException(), isNull);
    expect(find.byType(CornerSeat), findsNWidgets(4));
    expect(find.byType(PlayerStrip), findsNothing);
    expect(tester.getSize(find.byType(LudoBoardView)).width, greaterThan(300));
  });

  group('online', () {
    late FakeServices fakes;
    setUp(() => fakes = FakeServices(account: ali));

    /// With two pieces each, where [mine] and [theirs] are.
    Future<void> join(
      WidgetTester tester, {
      List<int> mine = const [-1, -1],
      List<int> theirs = const [-1, -1],
    }) async {
      fakes.rooms.current = RoomSnapshot(
        room: sampleRoom(
          status: RoomStatus.playing,
          rules: const GameRules.ludo(pieces: 2),
        ).copyWith(round: 1, turnSeat: 0),
        players: [
          aliInRoom.copyWith(state: {'corner': 0, 'pos': mine}),
          saraInRoom.copyWith(state: {'corner': 2, 'pos': theirs}),
        ],
      );
      Look.base.wear(tester, fakes);
      final app = await pumpApp(tester, fakes);
      app.navigation.open('/room/${fakes.rooms.current!.room.code}');
      await watch(tester);
    }

    List<int> piecesOf(int seat) => [
      ...const LudoEngine().read(fakes.rooms.current!).seats[seat].pieces,
    ];

    testWidgets('the die and the piece both go to the server', (tester) async {
      await join(tester, mine: [3, 10]);
      fakes.moves.dice.add([5]);
      await roll(tester);
      expect(said('tap a piece'), findsOne);
      expect(piecesOf(0), [3, 10]);
      await tester.tap(find.bySemanticsLabel(RegExp('Piece 2, ')));
      await watch(tester);
      expect(piecesOf(0), [3, 15]);
      expect(fakes.moves.seen, [null, 101]);
      expect(fakes.rooms.current!.room.turnSeat, 1);

      // And now a friend on another phone.
      await fakes.moves.theirRoll([6]);
      await watch(tester);
      await fakes.moves.theirPiece(0);
      await watch(tester);
      expect(piecesOf(1), [0, -1]);
      expect(tester.takeException(), isNull);
    });

    for (final skin in const [
      DiceSkin.classic,
      DiceSkin.ruby,
      DiceSkin.onyx,
      DiceSkin.mughal,
    ]) {
      testWidgets('the die is the one the player chose, ${skin.name}', (
        tester,
      ) async {
        fakes.progress.kept.value = sampleProgress().copyWith(
          equipped: {'dice': skin.name},
        );
        await join(tester, mine: [3, 10]);
        final die = find.descendant(
          of: find.byType(DieButton),
          matching: find.byType(Die),
        );
        expect(tester.widget<Die>(die).skin, skin);
      });
    }

    testWidgets('a face is as its pieces are', (tester) async {
      await join(tester);
      final seats = tester.widgetList<CornerSeat>(find.byType(CornerSeat));
      expect(seats, hasLength(2));
      for (final seat in seats) {
        expect(seat.info.color, seat.color);
        expect(seat.info.turn!.color, seat.color);
      }
    });

    testWidgets('teams sit at their corners there too', (tester) async {
      fakes.rooms.current = RoomSnapshot(
        room: sampleRoom(
          status: RoomStatus.playing,
          rules: const GameRules.ludo(teams: true),
          stake: 100,
        ).copyWith(round: 1, turnSeat: 0, pot: 400),
        players: [
          for (final (at, id) in ['ali', 'sara', 'omar', 'zoya'].indexed)
            RoomPlayer(
              userId: id,
              name: id,
              seat: at,
              state: {
                'corner': at,
                'pos': const [-1, -1, -1, -1],
              },
            ),
        ],
      );
      Look.base.wear(tester, fakes);
      final app = await pumpApp(tester, fakes);
      app.navigation.open('/room/${fakes.rooms.current!.room.code}');
      await watch(tester);
      expect(find.byType(CornerSeat), findsNWidgets(4));
      expect(find.text('Your team'), findsOne);
    });

    testWidgets('a piece that goes by itself is not sent all the time', (
      tester,
    ) async {
      await join(tester, mine: [3, -1]);
      fakes.moves.dice.add([5]);
      await tester.tap(find.byType(DieButton));
      await tester.pump();
      await tester.pump();
      fakes.moves.failure = const NetworkFailure();
      await watch(tester, 8);
      expect(fakes.moves.seen.length, inInclusiveRange(2, 3));
      fakes.moves.failure = null;
      await watch(tester, 10);
      expect(piecesOf(0), [8, -1]);
    });
  });

  test('the rules say what is played', () {
    final words = lookupAppLocalizations(const Locale('en'));
    List<String> titles(GameRules rules) => [
      for (final step in playGames[GameKind.ludo]!.howTo(rules, words))
        step.title,
    ];
    expect(titles(const GameRules.ludo()), contains('First home wins'));
    expect(titles(const GameRules.ludo(teams: true)), contains('Partners'));
    expect(
      playGames[GameKind.ludo]!.titleOf(
        const GameRules.ludo(teams: true, pieces: 2),
        words,
      ),
      'Ludo · Teams, 2 v 2 · Quick game',
    );
  });
}
