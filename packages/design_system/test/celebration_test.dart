import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

const _fawad = PlayerFace(name: 'Fawad', color: Color(0xFF2EC4B6));
const _omar = PlayerFace(name: 'Omar', color: Color(0xFFFF8FA3));

Widget _moment({
  VoidCallback? onAction,
  Future<bool> Function()? onCollect,
  int balance = 4200,
}) => CelebrationMoment(
  headline: 'Champion!',
  art: const TrophyArt(winners: [_fawad, _omar]),
  title: 'Friday Cup',
  subline: 'You beat Sara 3 to 1 in the final',
  rewards: const [
    RewardTile.count(kind: RewardKind.coins, amount: 5000, label: 'coins'),
  ],
  balance: balance,
  action: 'Collect',
  onAction: onAction ?? () {},
  onCollect: onCollect,
  busyLabel: 'Collecting…',
);

Future<void> _pump(WidgetTester tester, Widget child, {bool reduced = false}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 844),
            disableAnimations: reduced,
          ),
          child: Material(child: child),
        ),
      ),
    );

void main() {
  setUpAll(loadGameFonts);

  testWidgets('prizes run up to what was won', (tester) async {
    await _pump(tester, _moment());
    expect(find.text('0'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('0'), findsNothing);
    expect(find.text('+5,000'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('+5,000'), findsOneWidget);
  });

  testWidgets('a screen reader hears the whole prize at once', (tester) async {
    await _pump(tester, _moment());
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.bySemanticsLabel(RegExp(r'\+5,000')), findsOneWidget);
  });

  testWidgets('with reduced motion it says the same, standing still', (
    tester,
  ) async {
    await _pump(tester, _moment(), reduced: true);
    expect(tester.hasRunningAnimations, isFalse);
    for (final text in [
      'Champion!',
      'Friday Cup',
      'You beat Sara 3 to 1 in the final',
      '+5,000',
      '4,200',
      'Collect',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('collecting runs the balance up from what it was', (
    tester,
  ) async {
    await _pump(tester, _moment());
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('4,200'), findsOneWidget);
    await _pump(tester, _moment(balance: 9200));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('4,200'), findsNothing);
    expect(find.text('9,200'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('9,200'), findsOneWidget);
  });

  testWidgets('the button takes no second tap while it collects', (
    tester,
  ) async {
    var asked = 0;
    var isDone = false;
    var answer = Completer<bool>();
    await _pump(
      tester,
      _moment(
        onAction: () => isDone = true,
        onCollect: () {
          asked++;
          return answer.future;
        },
      ),
      reduced: true,
    );
    await tester.tap(find.text('Collect'));
    await tester.pump();
    await tester.tap(find.text('Collecting…'), warnIfMissed: false);
    expect(asked, 1);

    // It didn't work: the button is there again.
    answer.complete(false);
    answer = Completer();
    await tester.pump();
    await tester.pump();
    expect(isDone, isFalse);
    await tester.tap(find.text('Collect'));
    answer.complete(true);
    await tester.pump();
    await tester.pump();
    expect((asked, isDone), (2, true));
  });

  testWidgets('confetti lets taps through and comes to rest', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      Confetti(
        child: Center(
          child: GameButton(label: 'Under it', onPressed: () => taps++),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Under it'));
    expect(taps, 1);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a team shares one block and is read out together', (
    tester,
  ) async {
    await _pump(
      tester,
      const Podium(
        players: [
          PodiumPlayer(
            name: 'Fawad',
            color: Color(0xFF2EC4B6),
            partner: _omar,
            teamName: 'Fawad & Omar',
            place: 1,
            placeLabel: '1st',
            score: '8',
            unit: 'points',
          ),
        ],
      ),
    );
    expect(find.byType(GameAvatar), findsNWidgets(2));
    expect(find.text('1st'), findsOneWidget);
    expect(find.bySemanticsLabel('1st, Fawad & Omar, 8 points'), findsOne);
  });

  testWidgets('a tablet shows the results in two halves', (tester) async {
    tester.view
      ..physicalSize = const Size(1200, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: Material(
          child: ResultScaffold(
            title: 'Room',
            onBack: () {},
            hero: const ResultHero(
              tone: ResultTone.win,
              headline: 'Victory!',
              gameName: 'Double Six',
              players: [],
            ),
            children: const [GameCard(child: Text('The rest'))],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hero = tester.getRect(find.byType(ResultHero));
    final rest = tester.getRect(find.byType(GameCard));
    expect(rest.left, greaterThan(hero.right));
    expect(rest.top, hero.top);
  });
}
