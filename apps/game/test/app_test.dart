import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app.dart';

void main() {
  testWidgets('the app starts and shows its name', (tester) async {
    await tester.pumpWidget(const GameNightApp());
    expect(find.text('Game Night'), findsOneWidget);
  });
}
