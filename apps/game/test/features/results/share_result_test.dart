import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/results/share_result.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_services.dart';

/// A game from history. [ranks] and [scores] are Ali's, Sara's, and so on.
GameRecord _game(
  List<int> ranks,
  List<int> scores, {
  GameKind game = GameKind.doubleSix,
  Set<int> left = const {},
  GameRecordMatch? match,
}) => GameRecord(
  id: 'game-1',
  game: game,
  roomName: 'Friday night',
  round: 1,
  rules: GameRules.of(game),
  finishedAt: DateTime(2026, 12, 22),
  match: match,
  players: [
    for (final (seat, name) in const [
      'Ali Khan',
      'Sara',
      'Omar',
      'Zoya',
    ].take(ranks.length).indexed)
      GameRecordPlayer(
        userId: name.toLowerCase(),
        name: name,
        seat: seat,
        score: scores[seat],
        rank: ranks[seat],
        hasLeft: left.contains(seat),
      ),
  ],
);

void main() {
  setUpAll(loadFonts);

  Future<void> show(
    WidgetTester tester,
    GameRecord record, {
    String language = 'en',
    Board board = Board.classic,
  }) async {
    final fakes = FakeServices(account: ali);
    tester.view
      ..physicalSize = ShareCard.size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [servicesProvider.overrideWithValue(fakes.services)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: GameTheme.build(board, Brightness.light),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => SharedGameCard(
              SharedGame.ofRecord(record, AppLocalizations.of(context)),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  const doubles = GameKind.carrom;
  final games = {
    'win': (_game([1, 2], [44, 31]), 'Ali Khan wins!'),
    'loss': (_game([2, 1], [31, 44]), 'Sara wins!'),
    'tie': (_game([1, 1], [40, 40]), "It's a tie!"),
    'place': (_game([3, 1, 2, 4], [28, 44, 31, 12]), 'Sara wins!'),
    'team_win': (
      _game([1, 2, 1, 2], [12, 4, 12, 4], game: doubles),
      'Ali & Omar win!',
    ),
    'walkover': (_game([1, 2], [10, 3], left: {1}), 'Ali Khan wins!'),
  };

  for (final MapEntry(key: name, value: (record, headline)) in games.entries) {
    testWidgets('$name is told by name', (tester) async {
      await show(tester, record);
      expect(find.text(headline), findsOneWidget);
      expect(find.textContaining('You'), findsNothing);
      await expectLater(
        find.byType(SharedGameCard),
        matchesGoldenFile('goldens/share_$name.png'),
      );
    });
  }

  testWidgets("in Urdu, on the player's board", (tester) async {
    await show(
      tester,
      _game([1, 2], [44, 31]),
      language: 'ur',
      board: Board.values.last,
    );
    await expectLater(
      find.byType(SharedGameCard),
      matchesGoldenFile('goldens/share_urdu.png'),
    );
  });

  test('a match is named after its tournament', () {
    final shared = SharedGame.ofRecord(
      _game(
        [1, 2],
        [44, 31],
        match: const GameRecordMatch(
          tournamentId: 't1',
          tournament: 'Eid cup',
          round: 3,
          rounds: 3,
        ),
      ),
      lookupAppLocalizations(const Locale('en')),
    );
    expect(shared.place, 'Eid cup');
    expect(shared.link, 'https://play.fawadiqbal.dev/game/game-1/');
  });
}
