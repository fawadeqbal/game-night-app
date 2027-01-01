import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/features/play/cards/card_cover.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';
import 'package:gn_game_render/gn_game_render.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_cards.dart';
import '../../support/fake_services.dart';
import '../../support/looks.dart';
import '../../support/pump_app.dart';
import '../../support/samples.dart';

const _rung = RungEngine();
const _callBreak = CallBreakEngine();
const _bluff = BluffEngine();

/// Everyone's cards in a hand of Rung or Call Break that has begun.
const _hands = {
  0: 'KS 4S JH 5H 4H 2H KC TC 5C 2C QD 6D 4D',
  1: 'AS 2S AH 3H AC 3C AD KD 2D 3D 5D 7D 8D',
  2: 'QS JS TS QH TH 9H QC JC 9C 4C JD TD 9D',
  3: '9S 8S 7S 6S 5S 3S KH 8H 7H 6H 8C 7C 6C',
};

void main() {
  setUpAll(loadFonts);

  late FakeServices fakes;
  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.config.kept.value = withCards;
  });

  Future<void> wait(WidgetTester tester, int milliseconds) async {
    for (var at = 0; at < milliseconds; at += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  RoomSnapshot room(GameRules rules, int players) => RoomSnapshot(
    room: sampleRoom(
      name: 'Card night',
      status: RoomStatus.playing,
      rules: rules,
    ).copyWith(round: 1),
    players: cardPlayers(players),
  );

  /// A table with [hands] on it, and Ali in seat [mine].
  FakeCards deal<S extends GameState, M>(
    CardEngine<S, M> engine,
    GameRules rules,
    int players, {
    Map<int, String>? hands,
    Map<String, Object?> state = const {},
    int? mine = 0,
  }) {
    final cards = FakeCards(
      engine as CardEngine<GameState, Object?>,
      room(rules, players),
      mine: mine,
    );
    if (hands != null) cards.give(hands, state);
    fakes.moves.cards = cards;
    return cards;
  }

  /// Hearts are the rung, or the calls are made, and Ali leads.
  FakeCards rung({RungRules rules = const RungRules()}) => deal(
    _rung,
    rules,
    4,
    hands: _hands,
    state: {
      'rung': 'H',
      'n': [13, 13, 13, 13],
    },
  );
  FakeCards callBreak() => deal(
    _callBreak,
    const CallBreakRules(hands: 3),
    4,
    hands: _hands,
    state: {
      'bids': [2, 5, 1, 3],
    },
  );
  FakeCards bluff({String mine = 'AS KS KH 2D', String sara = '4S 5S 6S 8D'}) =>
      deal(
        _bluff,
        const BluffRules(),
        4,
        hands: {0: mine, 1: sara, 2: '6H 7S 8S', 3: '9S TS JS QS'},
        state: {
          'n': [mine.split(' ').length, sara.split(' ').length, 3, 4],
        },
      );

  Future<void> open(
    WidgetTester tester, {
    Look look = Look.base,
    Locale locale = const Locale('en'),
    bool isMoving = false,
  }) async {
    fakes.rooms.current = fakes.moves.cards!.shown;
    look.wear(tester, fakes);
    final app = await pumpApp(tester, fakes, locale: locale);
    if (isMoving) {
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    }
    app.navigation.open('/room/abc234');
    await wait(tester, 3000);
  }

  /// Without the stars round what is bold.
  String? line(WidgetTester tester) => tester
      .widget<StatusPill>(find.byType(StatusPill))
      .text
      ?.replaceAll('*', '');
  String hint(WidgetTester tester) =>
      tester.widget<HintPill>(find.byType(HintPill)).title;
  List<String> hand(WidgetTester tester) =>
      PlayingCard.codesOf(tester.widget<CardHand>(find.byType(CardHand)).cards);

  Future<void> tapCard(WidgetTester tester, String code) async {
    await tester.tapAt(
      tester.getTopLeft(find.byKey(ValueKey(code))) + const Offset(8, 10),
    );
    await tester.pump();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pump();
  }

  group('on every phone', () {
    for (final look in Look.values) {
      testWidgets('Rung, following a suit (${look.name})', (tester) async {
        final cards = rung()
          ..give(_hands, {
            'rung': 'H',
            'n': [13, 13, 12, 13],
            'lead': 2,
            'trick': ['QC'],
          });
        expect(cards.turn, 0);
        await open(tester, look: look);
        expect(hint(tester), 'Your turn');
        expect(find.text('Clubs were led'), findsOne);
        await look.checkOwn('rung');
      });

      testWidgets('Call Break, making a call (${look.name})', (tester) async {
        deal(_callBreak, const CallBreakRules(), 4, hands: _hands);
        await open(tester, look: look);
        expect(line(tester), 'Count your sure tricks and make your call');
        await look.checkOwn('call-break');
      });

      testWidgets('Bluff, with two cards chosen (${look.name})', (
        tester,
      ) async {
        final cards = bluff()
          ..act(const {
            't': 'play',
            'cards': ['KS'],
            'r': 'K',
          });
        for (var seat = 1; seat < 4; seat++) {
          cards.act(
            seat == 3
                ? const {
                    't': 'play',
                    'cards': ['9S', 'TS'],
                    'r': 'K',
                  }
                : const {'t': 'pass'},
          );
        }
        await open(tester, look: look);
        await tapCard(tester, 'KH');
        await tapCard(tester, '2D');
        await wait(tester, 400);
        expect(find.text('Say \u20662 × K\u2069'), findsOne);
        await look.checkOwn('bluff');
      });

      for (final (name, start) in <(String, void Function())>[
        ('rung', rung),
        ('call break', callBreak),
        ('bluff', bluff),
      ]) {
        testWidgets('$name in Urdu (${look.name})', (tester) async {
          start();
          await open(tester, look: look, locale: const Locale('ur'));
          expect(hint(tester), 'آپ کی باری');
          expect(tester.takeException(), isNull);
        });
      }
    }

    for (final locale in const [Locale('en'), Locale('ur')]) {
      for (final (name, start) in <(String, void Function())>[
        ('rung', rung),
        ('call break', () => deal(_callBreak, const CallBreakRules(), 4)),
        ('bluff', () => deal(_bluff, const BluffRules(), 6)),
      ]) {
        testWidgets('large text on a small phone, $name $locale', (
          tester,
        ) async {
          start();
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await open(tester, look: Look.small, locale: locale);
          expect(tester.takeException(), isNull);
          // The cards can still be reached.
          final box = tester.getRect(find.byType(CardHand));
          expect(box.bottom, lessThan(Look.small.size.height));
        });
      }
    }
  });

  group('Rung', () {
    testWidgets('five cards, the suit, and then all thirteen', (tester) async {
      final cards = deal(_rung, const RungRules(), 4);
      await open(tester, isMoving: true);
      expect(hand(tester), hasLength(5));
      expect(line(tester), 'Look at your five cards and choose the rung');
      await tester.tap(
        find.descendant(
          of: find.byType(ChoiceKeys<CardSuit>),
          matching: find.byType(SuitSign).at(1),
        ),
      );
      await wait(tester, 1500);
      expect(fakes.moves.cardMoves.single['t'], 'rung');
      expect(fakes.moves.cardMoves.single['r'], 'H');
      expect(hand(tester), hasLength(13));
      expect(hand(tester).toSet(), {
        ...PlayingCard.codesOf(cards.held.hands[0]!),
      });
      expect(line(tester), 'Start with any card');
    });

    testWidgets('a card that has to wait says why', (tester) async {
      rung().give(_hands, {
        'rung': 'H',
        'lead': 2,
        'trick': ['QC'],
      });
      await open(tester);
      await tapCard(tester, 'KS');
      expect(line(tester), 'Follow the suit: you have Clubs');
      expect(fakes.moves.cardMoves, isEmpty);
      await tapCard(tester, 'KC');
      expect(fakes.moves.cardMoves.single['c'], 'KC');
    });

    testWidgets('a card that was refused is back in the hand', (tester) async {
      rung();
      await open(tester);
      fakes.moves.failure = const NetworkFailure();
      await tapCard(tester, 'KS');
      await wait(tester, 600);
      expect(hand(tester), contains('KS'));
      fakes.moves.failure = null;
      await tapCard(tester, 'KS');
      await wait(tester, 600);
      expect(hand(tester), isNot(contains('KS')));
      expect(hint(tester), "Sara's turn");
    });

    testWidgets('says who takes the trick, and partners win together', (
      tester,
    ) async {
      deal(
        _rung,
        const RungRules(),
        4,
        hands: {0: 'AS', 1: '2S', 2: '3S', 3: '4S'},
        state: {
          'rung': 'H',
          'n': [1, 1, 1, 1],
          'won': [6, 6],
        },
      );
      await open(tester, isMoving: true);
      await tapCard(tester, 'AS');
      await wait(tester, 500);
      for (var at = 0; at < 3; at++) {
        await fakes.moves.theirCards();
        await wait(tester, 500);
      }
      expect(line(tester), 'You take the trick');
      await wait(tester, 6000);
      expect(find.text('Your team wins!'), findsOne);
      expect(find.text('7 tricks to 6.'), findsOne);
      expect(find.text('Ali & Omar'), findsOne);
    });

    testWidgets('to 5 points a hand ends with its points', (tester) async {
      deal(
        _rung,
        const RungRules(target: 5),
        4,
        hands: {0: '2S', 1: 'AS', 2: '3S', 3: '4S'},
        state: {
          'rung': 'H',
          'n': [1, 1, 1, 1],
          'won': [6, 6],
        },
      );
      await open(tester, isMoving: true);
      await tapCard(tester, '2S');
      await wait(tester, 500);
      for (var at = 0; at < 3; at++) {
        await fakes.moves.theirCards();
        await wait(tester, 500);
      }
      await wait(tester, 1500);
      final RoundCard(:title, :points, :next) = tester.widget(
        find.byType(RoundCard),
      );
      expect(title, 'Sara & Hina win!');
      expect(points, endsWith('+2'));
      expect(next, 'Sara chooses the next rung');
      await wait(tester, 5000);
      expect(find.byType(RoundCard), findsNothing);
      expect(hand(tester), hasLength(5));
      expect(line(tester), 'Sara is choosing the rung');
    });
  });

  group('Call Break', () {
    testWidgets('a call is made, and everyone sees it', (tester) async {
      deal(_callBreak, const CallBreakRules(), 4, hands: _hands);
      await open(tester, isMoving: true);
      await tapText(tester, '3');
      await wait(tester, 300);
      expect(line(tester), 'You call 3');
      expect(fakes.moves.cardMoves.single['n'], 3);
      await wait(tester, 1000);
      await fakes.moves.theirCards(move: const {'t': 'bid', 'n': 5});
      await wait(tester, 300);
      expect(line(tester), 'Sara calls 5');
    });

    testWidgets('a higher card has to be played', (tester) async {
      callBreak().give(_hands, {
        'bids': [2, 5, 1, 3],
        'lead': 2,
        'trick': ['JC', '8C'],
        'n': [13, 13, 12, 12],
      });
      await open(tester);
      await tapCard(tester, '5C');
      expect(line(tester), 'Play a higher card of Clubs: you have one');
      await tapCard(tester, 'KC');
      expect(fakes.moves.cardMoves.single['c'], 'KC');
    });
  });

  group('Bluff', () {
    testWidgets('cards are chosen, named and put down', (tester) async {
      bluff();
      await open(tester);
      expect(find.text('Choose cards'), findsOne);
      await tapCard(tester, 'KS');
      await tapCard(tester, 'AS');
      await tapText(tester, 'Play 2 cards');
      expect(find.text('What do you say they are?'), findsOne);
      await tapText(tester, 'K');
      expect(fakes.moves.cardMoves.single, {
        't': 'play',
        'cards': ['KS', 'AS'],
        'r': 'K',
      });
      await wait(tester, 800);
      expect(hand(tester), ['KH', '2D']);
      expect(line(tester), 'You said \u20662 × K\u2069');
    });

    testWidgets('no more than four', (tester) async {
      bluff(mine: 'AS KS KH 2D 3D');
      await open(tester);
      for (final code in ['AS', 'KS', 'KH', '2D', '3D']) {
        await tapCard(tester, code);
      }
      expect(line(tester), 'Four cards at most');
      expect(find.text('Play 4 cards'), findsOne);
    });

    testWidgets("calling before one's turn, and what it turns over", (
      tester,
    ) async {
      final cards = bluff();
      await open(tester, isMoving: true);
      await tapCard(tester, '2D');
      await tapText(tester, 'Play 1 card');
      await tapText(tester, 'K');
      await wait(tester, 800);
      await fakes.moves.theirCards(
        move: const {
          't': 'play',
          'cards': ['4S', '5S'],
          'r': 'K',
        },
      );
      await wait(tester, 1000);
      // It is Omar's turn, and nobody but Sara knows what they are.
      expect(cards.turn, 2);
      expect(line(tester), 'Sara says \u20662 × K\u2069');
      await tapText(tester, 'Bluff!');
      expect(fakes.moves.cardMoves.last['t'], 'call');
      await wait(tester, 1100);
      expect(line(tester), 'It was a bluff! Sara takes 3 cards');
      await wait(tester, 5000);
      expect(cards.turn, 0);
      expect(hint(tester), 'Your turn');
      expect(hand(tester), hasLength(3));
    });

    testWidgets('a wrong call brings the cards into the hand', (tester) async {
      bluff(sara: 'KD 5S');
      await open(tester, isMoving: true);
      await tapCard(tester, '2D');
      await tapText(tester, 'Play 1 card');
      await tapText(tester, 'K');
      await wait(tester, 800);
      await fakes.moves.theirCards(
        move: const {
          't': 'play',
          'cards': ['KD'],
          'r': 'K',
        },
      );
      await wait(tester, 1000);
      await tapText(tester, 'Bluff!');
      await wait(tester, 1100);
      expect(line(tester), 'It was true! You take 2 cards');
      await wait(tester, 5000);
      expect(hand(tester), ['AS', 'KS', 'KH', 'KD', '2D']);
      expect(hint(tester), "Sara's turn");
    });
  });

  testWidgets('a stranger with the code sees no cards and has no buttons', (
    tester,
  ) async {
    for (final (engine, rules) in <(CardEngine<GameState, Object?>, GameRules)>[
      (_rung, const RungRules()),
      (_bluff, const BluffRules()),
    ]) {
      fakes = FakeServices(account: const Account(id: 'zoya', isGuest: false));
      fakes.config.kept.value = withCards;
      final cards = deal(engine, rules, 4, mine: null);
      expect(
        cards.shown.room.state.containsKey(HeldCards.key),
        isFalse,
        reason: 'the server tells them nothing',
      );
      await open(tester);
      expect(find.byType(CardHand), findsNothing);
      expect(find.text('Choose cards'), findsNothing);
      expect(find.byType(ChoiceKeys<CardSuit>), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await wait(tester, 300);
    }
  });

  testWidgets('says when the clock played for someone', (tester) async {
    rung();
    await open(tester);
    await fakes.moves.theirCards(isAuto: true);
    await wait(tester, 1500);
    expect(line(tester), 'Your time ran out, so your turn was played for you');
  });

  testWidgets('a screen reader can play it', (tester) async {
    final handle = tester.ensureSemantics();
    rung();
    await open(tester);
    expect(find.bySemanticsLabel('King of Spades'), findsOne);
    tester.semantics.tap(find.semantics.byLabel('King of Spades'));
    await wait(tester, 800);
    expect(fakes.moves.cardMoves.single['c'], 'KS');
    handle.dispose();
  });

  group('on one phone', () {
    for (final game in ['rung', 'call_break', 'bluff']) {
      testWidgets('$game: nobody sees a card before the phone is theirs', (
        tester,
      ) async {
        Look.small.wear(tester, fakes);
        final app = await pumpApp(tester, fakes, chance: Random(2));
        await app.open('/offline/$game');
        await tester.tap(find.byType(DockButton).last);
        await wait(tester, 3000);
        expect(find.byType(CardCover), findsOne);
        expect(find.byType(CardHand), findsNothing);
        expect(find.text('Pass the phone to Ali'), findsOne);
        await tapText(tester, 'Show my cards');
        await wait(tester, 300);
        expect(find.byType(CardHand), findsOne);
        switch (game) {
          case 'rung':
            await tester.tap(
              find.descendant(
                of: find.byType(ChoiceKeys<CardSuit>),
                matching: find.byType(SuitSign).first,
              ),
            );
            await wait(tester, 2000);
            // The same player leads, with the cards still in their hand.
            expect(find.byType(CardHand), findsOne);
            await tapCard(tester, hand(tester).first);
          case 'call_break':
            await tapText(tester, '3');
          case 'bluff':
            await tapCard(tester, hand(tester).first);
            await tapText(tester, 'Play 1 card');
            await tapText(tester, '7');
        }
        await wait(tester, 2500);
        expect(find.byType(CardCover), findsOne);
        expect(find.byType(CardHand), findsNothing);
        expect(find.text('Pass the phone to Player 2'), findsOne);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('against the computer', () {
    for (final game in ['rung', 'call_break', 'bluff']) {
      testWidgets('$game: the others play by themselves', (tester) async {
        Look.small.wear(tester, fakes);
        final app = await pumpApp(tester, fakes, chance: Random(4));
        await app.open('/cpu/$game');
        await tester.tap(find.byType(DockButton).last);
        await wait(tester, 3000);
        expect(find.byType(CardCover), findsNothing);
        switch (game) {
          case 'rung':
            await tester.tap(
              find.descendant(
                of: find.byType(ChoiceKeys<CardSuit>),
                matching: find.byType(SuitSign).first,
              ),
            );
            await wait(tester, 2000);
            await tapCard(tester, hand(tester).first);
          case 'call_break':
            await tapText(tester, '2');
          case 'bluff':
            await tapCard(tester, hand(tester).first);
            await tapText(tester, 'Play 1 card');
            await tapText(tester, '7');
        }
        final before = hand(tester).length;
        // Until it is this player's turn again.
        for (var at = 0; at < 60 && hint(tester) != 'Your turn'; at++) {
          await wait(tester, 500);
          if (game == 'call_break' && hint(tester) == 'Your turn') break;
        }
        expect(hint(tester), 'Your turn');
        expect(before, greaterThan(0));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
