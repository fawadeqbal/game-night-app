import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/features/rules/how_to_play.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';

import '../support/fake_cards.dart';
import '../support/fake_services.dart';
import '../support/looks.dart';
import '../support/pump_app.dart';
import '../support/samples.dart';
import '../support/saved_games.dart';

const _out = String.fromEnvironment('OUT');
const _which = String.fromEnvironment('WHICH', defaultValue: '.');

RoomSnapshot _room(GameRules rules, int players, {int stake = 0}) =>
    RoomSnapshot(
      room: sampleRoom(
        name: 'Friday night',
        status: RoomStatus.playing,
        rules: rules,
        stake: stake,
      ).copyWith(round: 1, pot: stake * players),
      players: cardPlayers(players),
    );

void main() {
  setUpAll(() async {
    await loadFonts();
    await loadAllLookArt();
  });
  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress(coins: 12480, gems: 36);
    fakes.config.kept.value = withCards;
  });

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var at = 0; at < ms; at += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await tester.pump(const Duration(milliseconds: 5));
    }
    await shoot(tester, '$_out/$name.png');
  }

  FakeCards deal(GameRules rules, int players, {int stake = 0, int seed = 7}) {
    final engine =
        playGames[rules.game]!.engine as CardEngine<GameState, Object?>;
    final cards = FakeCards(
      engine,
      _room(rules, players, stake: stake),
      seed: seed,
    );
    fakes.moves.cards = cards;
    fakes.rooms.current = cards.shown;
    return cards;
  }

  for (final (name, look, locale) in const [
    ('', Look.base, Locale('en')),
    ('small_', Look.small, Locale('en')),
    ('dark_', Look.dark, Locale('en')),
    ('ur_', Look.base, Locale('ur')),
  ]) {
    if (!RegExp(_which).hasMatch(name.isEmpty ? 'base_' : name)) continue;
    Future<TestApp> start(WidgetTester tester) {
      look.wear(tester, fakes);
      return pumpApp(tester, fakes, locale: locale, chance: Random(3));
    }

    Future<void> open(WidgetTester tester) async {
      await start(tester).then((app) {
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
        app.navigation.open('/room/abc234');
      });
      await wait(tester, 2500);
    }

    Future<void> tapCard(WidgetTester tester, PlayingCard card) async {
      await tester.tapAt(
        tester.getTopLeft(find.byKey(ValueKey(card.code))) +
            const Offset(10, 12),
      );
      await wait(tester, 50);
    }

    /// The others play until it is Ali's turn.
    Future<void> others(WidgetTester tester, FakeCards cards) async {
      while (cards.turn != null && cards.turn != 0) {
        await fakes.moves.theirCards();
        await wait(tester, 500);
      }
    }

    testWidgets('${name}rung', (tester) async {
      final cards = deal(const RungRules(target: 5), 4);
      await open(tester);
      await shot(tester, '${name}rung_1_choose');
      await tester.tap(find.byType(SuitSign).at(1));
      await wait(tester, 400);
      await shot(tester, '${name}rung_2_called');
      await wait(tester, 1500);
      await shot(tester, '${name}rung_3_lead');
      final state = const RungEngine().read(cards.all);
      await tapCard(tester, state.handOf(0)!.first);
      await wait(tester, 100);
      await shot(tester, '${name}rung_4_flying');
      await wait(tester, 400);
      await fakes.moves.theirCards();
      await wait(tester, 500);
      await fakes.moves.theirCards();
      await wait(tester, 500);
      await shot(tester, '${name}rung_5_middle');
      await fakes.moves.theirCards();
      await wait(tester, 600);
      await shot(tester, '${name}rung_6_trick');
      await wait(tester, 1500);
      await others(tester, cards);
      await shot(tester, '${name}rung_7_follow');
      // On to the end of the hand.
      while (cards.turn != null &&
          const RungEngine().read(cards.all).hand == 1) {
        if (cards.turn == 0) {
          final now = const RungEngine().read(cards.all);
          await fakes.moves.theirCards(
            move: RungPlay(now.allowed!.first).toMap(),
            seat: 0,
          );
        } else {
          await fakes.moves.theirCards();
        }
        await wait(tester, 1800);
      }
      await wait(tester, 800);
      await shot(tester, '${name}rung_8_hand_over');
      await wait(tester, 6000);
      await shot(tester, '${name}rung_9_next');
    });

    testWidgets('${name}rung end', (tester) async {
      final cards = deal(const RungRules(isDouble: true), 4, stake: 100);
      await open(tester);
      while (cards.turn != null) {
        await fakes.moves.theirCards(
          move: cards.turn == 0
              ? switch (const RungEngine().read(cards.all)) {
                  RungState(trumps: null) =>
                    const RungCall(CardSuit.spades).toMap(),
                  final now => RungPlay(now.allowed!.first).toMap(),
                }
              : null,
          seat: cards.turn == 0 ? 0 : null,
        );
        await wait(tester, 1500);
      }
      await shot(tester, '${name}rung_end_1');
      await wait(tester, 5000);
      await shot(tester, '${name}rung_end_2_result');
      await wait(tester, 4000);
    });

    testWidgets('${name}call break', (tester) async {
      final cards = deal(const CallBreakRules(hands: 3), 4);
      await open(tester);
      await shot(tester, '${name}callbreak_1_call');
      await tester.tap(find.text('3').first);
      await wait(tester, 300);
      await shot(tester, '${name}callbreak_2_said');
      await wait(tester, 1000);
      await others(tester, cards);
      await wait(tester, 1000);
      await shot(tester, '${name}callbreak_3_play');
      for (var turn = 0; cards.turn != null && turn < 52; turn++) {
        if (cards.turn == 0) {
          final now = const CallBreakEngine().read(cards.all);
          if (turn >= 8 && turn < 12) {
            await shot(tester, '${name}callbreak_4_middle');
          }
          await fakes.moves.theirCards(
            move: CallBreakPlay(now.allowed!.first).toMap(),
            seat: 0,
          );
        } else {
          await fakes.moves.theirCards();
        }
        await wait(tester, 1800);
      }
      await wait(tester, 600);
      await shot(tester, '${name}callbreak_5_hand_over');
      await wait(tester, 6000);
    });

    for (final players in [3, 6]) {
      testWidgets('${name}bluff $players', (tester) async {
        final cards = deal(const BluffRules(), players);
        await open(tester);
        final own = PlayingCard.sortedByRank(
          const BluffEngine().read(cards.all).handOf(0)!,
        );
        await shot(tester, '${name}bluff${players}_1_start');
        await tapCard(tester, own[0]);
        await tapCard(tester, own[3]);
        await wait(tester, 300);
        await shot(tester, '${name}bluff${players}_2_chosen');
        await tester.tap(find.byType(GameButton).first);
        await wait(tester, 300);
        await shot(tester, '${name}bluff${players}_3_name');
        await tester.tap(find.text('K').last);
        await wait(tester, 200);
        await shot(tester, '${name}bluff${players}_4_flying');
        await wait(tester, 1000);
        final state = const BluffEngine().read(cards.all);
        final next = state.turn!;
        await fakes.moves.theirCards(
          move: BluffPlay(
            state.handOf(next)!.take(3).toList(),
            state.rank!,
          ).toMap(),
          seat: next,
        );
        await wait(tester, 1000);
        await shot(tester, '${name}bluff${players}_5_call');
        await tester.tap(find.byType(GameButton).last);
        await wait(tester, 350);
        await shot(tester, '${name}bluff${players}_6_called');
        await wait(tester, 1200);
        await shot(tester, '${name}bluff${players}_7_shown');
        await wait(tester, 2200);
        await shot(tester, '${name}bluff${players}_8_taken');
        await wait(tester, 3000);
      });
    }

    testWidgets('${name}bluff end', (tester) async {
      final cards = deal(const BluffRules(), 4);
      cards.give(
        {0: 'AS', 1: 'KS 2D 3D', 2: '4S 5S', 3: '6S 7S 8S 9S'},
        {
          'n': [1, 3, 2, 4],
        },
      );
      fakes.rooms.current = cards.shown;
      await open(tester);
      await fakes.moves.theirCards(
        move: BluffPlay([PlayingCard.of('AS')], 14).toMap(),
        seat: 0,
      );
      await wait(tester, 1000);
      await shot(tester, '${name}bluff_end_0_last');
      await fakes.moves.theirCards(
        move: const BluffCall().toMap(),
        seat: 2,
      );
      await wait(tester, 4200);
      await shot(tester, '${name}bluff_end_1');
      await wait(tester, 5000);
      await shot(tester, '${name}bluff_end_2_result');
      await wait(tester, 4000);
    });

    testWidgets('${name}one phone', (tester) async {
      final app = await start(tester);
      await app.open('/offline/rung');
      await shot(tester, '${name}one_1_setup');
      await tester.tap(find.byType(DockButton));
      await wait(tester, 2500);
      await shot(tester, '${name}one_2_cover');
      await tester.tap(find.byType(GameButton).first);
      await wait(tester, 600);
      await shot(tester, '${name}one_3_open');
    });

    testWidgets('${name}computer', (tester) async {
      for (final game in ['rung', 'call_break', 'bluff']) {
        final app = await start(tester);
        await app.open('/cpu/$game');
        await shot(tester, '${name}cpu_${game}_setup');
        await app.open('/new/$game');
        await shot(tester, '${name}new_$game');
        await tester.pumpWidget(const SizedBox());
        await wait(tester, 200);
      }
    });

    testWidgets('${name}more', (tester) async {
      for (final game in [
        GameKind.rung,
        GameKind.callBreak,
        GameKind.bluff,
      ]) {
        final app = await start(tester);
        await app.open('/cpu/${game.id}');
        await tester.tap(find.byType(HowToButton));
        await tester.pumpAndSettle();
        await shot(tester, '${name}how_${game.id}_1');
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -450));
        await tester.pumpAndSettle();
        await shot(tester, '${name}how_${game.id}_2');
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -900));
        await tester.pumpAndSettle();
        await shot(tester, '${name}how_${game.id}_3');
        fakes.history.record = cardGame(game, isLongest: true);
        await app.open('/game/a-game');
        await shot(tester, '${name}card_${game.id}_1');
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await tester.pumpAndSettle();
        await shot(tester, '${name}card_${game.id}_2');
        await tester.pumpWidget(const SizedBox());
        await wait(tester, 200);
      }
      final app = await start(tester);
      await app.open('/cpu');
      for (var at = 0; at < 6; at++) {
        await tester.fling(
          find.byType(PageView).first,
          const Offset(-300, 0),
          1500,
        );
        await tester.pumpAndSettle();
      }
      await shot(tester, '${name}pick_rung');
      await app.open('/new/rung');
      await tester.tap(
        find.descendant(
          of: find.byType(ChosenRow).last,
          matching: find.byType(Text),
        ).last,
      );
      await tester.pumpAndSettle();
      await shot(tester, '${name}rules_rung');
    });

    testWidgets('${name}lobby', (tester) async {
      for (final (game, stake) in const [
        (RungRules(), 100),
        (BluffRules(), 0),
      ]) {
        final lobby = sampleLobby(
          rules: game,
          players: cardPlayers(game is BluffRules ? 2 : 4),
          stake: stake,
        );
        fakes.rooms.current = lobby.copyWith(
          room: lobby.room.copyWith(
            maxPlayers: game is BluffRules ? 6 : 4,
            isPublic: false,
          ),
        );
        final app = await start(tester);
        await app.open('/room/mkem2k');
        await shot(tester, '${name}lobby_${game.game.id}_1');
        await tester.drag(find.text('MKEM2K'), const Offset(0, -500));
        await tester.pumpAndSettle();
        await shot(tester, '${name}lobby_${game.game.id}_2');
        await tester.pumpWidget(const SizedBox());
        await wait(tester, 200);
      }
    });

    testWidgets('${name}art', (tester) async {
      look.wear(tester, fakes);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ScreenShot(
            child: ColoredBox(
              color: const Color(0xFF1F5B45),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final code in [
                    'AS', 'KS', 'QS', 'JS', 'KH', 'QH', 'JH', 'AD', 'TC', //
                    '7D', '2C',
                  ])
                    CardView(PlayingCard.of(code), width: 86),
                  const CardView(null, width: 86),
                  for (final one in [
                    GameLook.rung,
                    GameLook.callBreak,
                    GameLook.bluff,
                  ])
                    GameArt(one, width: 180),
                ],
              ),
            ),
          ),
        ),
      );
      await shot(tester, '${name}art');
    });
  }
}
