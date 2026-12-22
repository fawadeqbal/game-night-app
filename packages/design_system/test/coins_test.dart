import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget page(Widget child) => MaterialApp(
    theme: GameTheme.build(Board.classic, Brightness.light),
    home: Scaffold(body: child),
  );

  testWidgets('every entry is in the pot when its coins have landed', (
    tester,
  ) async {
    final progress = AnimationController(vsync: tester);
    addTearDown(progress.dispose);
    await tester.pumpWidget(
      page(
        PotCard(
          colors: LitCard.ranked,
          title: 'Table',
          tier: 1,
          pot: 1000,
          entry: 500,
          players: const [
            MatchFace(avatar: SizedBox(), name: 'Ali'),
            MatchFace(avatar: SizedBox(), name: 'Sara'),
          ],
          potLabel: 'in the pot',
          winnerLabel: 'Winner takes',
          progress: progress,
          time: const Duration(seconds: 3),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('0'), findsOne);
    progress.value = 1.2 / 3;
    await tester.pump();
    expect(find.text('250'), findsOne);
    progress.value = 1;
    await tester.pump();
    expect(find.text('1,000'), findsOne);
  });

  testWidgets('collecting sends the coins to the balance first', (
    tester,
  ) async {
    var collected = 0;
    await tester.pumpWidget(
      page(
        CelebrationMoment(
          headline: 'You won the pot!',
          art: const CoinPile(tier: 1, width: 100),
          title: 'Every coin is yours',
          winnings: 1400,
          balance: 100,
          hasConfetti: false,
          action: 'Collect',
          onAction: () => collected++,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('100'), findsOne);
    await tester.tap(find.text('Collect'));
    await tester.tap(find.text('Collect'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));
    expect(collected, 0);
    expect(find.text('100'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('1,500'), findsOne);
    expect(collected, 1);
  });
}
