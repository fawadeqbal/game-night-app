import 'package:flutter_test/flutter_test.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_testing/gn_testing.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/square.dart';

PodiumPlayer _player(
  String name,
  int color,
  int place,
  String score, {
  bool me = false,
  bool forfeit = false,
}) => PodiumPlayer(
  name: name,
  color: Color(color),
  place: place,
  placeLabel: const ['', '1st', '2nd', '3rd', '4th'][place],
  score: score,
  unit: 'points',
  me: me,
  forfeit: forfeit,
);

ResultHero _hero(
  ResultTone tone,
  String headline,
  String subline,
  List<PodiumPlayer> players, {
  Widget tag = const ResultTag(label: 'Friends', icon: SquareIcon()),
  List<Widget> chips = const [],
  bool enter = false,
}) => ResultHero(
  tone: tone,
  headline: headline,
  subline: subline,
  gameName: 'Double Six',
  gameArt: const IconTheme(
    data: IconThemeData(color: GameColors.onFelt, size: 46),
    child: SquareIcon(),
  ),
  place: 'Friday night',
  tag: tag,
  players: players,
  chips: chips,
  enter: enter,
);

const _fawad = 0xFF2EC4B6;
const _sara = 0xFFFF8FA3;

ResultHero _win({bool enter = false}) => _hero(
  ResultTone.win,
  'Victory!',
  'Top score of 48.',
  [
    _player('Fawad', _fawad, 1, '48', me: true),
    _player('Sara', _sara, 2, '36'),
    _player('Omar', 0xFF8ECAE6, 3, '30'),
    _player('Zain', 0xFFB9E769, 4, '21', me: true),
  ],
  tag: const ResultTag(
    label: 'Ranked',
    detail: 'Season 3',
    icon: SquareIcon(),
    gold: true,
  ),
  chips: const [
    ResultChip(label: '12 min', icon: SquareIcon()),
    ResultChip(label: 'Rules', icon: SquareIcon()),
  ],
  enter: enter,
);

/// The results samples in tools/tokens/extract_components.py, with their
/// box height.
final _samples = <String, (Widget, double)>{
  'hero_win': (_win(), 580),
  'hero_lose': (
    _hero(ResultTone.lose, 'Defeat', 'Top score of 48.', [
      _player('Sara', _sara, 1, '48'),
      _player('Fawad', _fawad, 2, '36', me: true),
    ]),
    480,
  ),
  'hero_tie': (
    _hero(ResultTone.tie, 'Draw!', 'Same score.', [
      _player('Sara', _sara, 1, '36'),
      _player('Fawad', _fawad, 1, '36', me: true),
    ]),
    480,
  ),
  'rewards': (
    const RewardsCard(
      title: 'Rewards',
      tiles: [
        RewardTile(
          kind: RewardKind.coins,
          icon: CoinIcon(size: 26),
          value: '+200',
          label: 'coins',
        ),
        RewardTile(
          kind: RewardKind.gems,
          icon: GemIcon(size: 26),
          value: '+5',
          label: 'gems',
        ),
        RewardTile(
          kind: RewardKind.ranked,
          icon: SquareIcon(),
          value: '+12',
          label: 'ranked · 240 total',
        ),
        LevelTile(level: 'Lv 7', from: .2, to: .6, label: '60% to Lv 8'),
      ],
      lines: [Text('Challenge done')],
    ),
    340,
  ),
  'level_up': (
    const RewardsCard(
      title: 'Rewards',
      tiles: [
        LevelTile(level: 'Lv 8', to: .3, label: 'Level up!', levelUp: true),
        RewardTile(kind: RewardKind.rankedLoss, value: '-8', label: 'ranked'),
      ],
    ),
    200,
  ),
  'result_rows': (
    const ResultRowsCard(
      title: 'How everyone played',
      rows: [
        ResultRow(
          place: '1',
          name: 'Fawad',
          color: Color(_fawad),
          tag: 'you',
          note: '12 rolls · 1 cancelled',
          score: '48',
          winner: true,
          me: true,
        ),
        ResultRow(
          place: '2',
          name: 'Sara',
          color: Color(_sara),
          note: '11 rolls · 3 cancelled',
          score: '36',
        ),
      ],
    ),
    260,
  ),
};

const _sets = [
  (Board.classic, Brightness.light),
  (Board.arcade, Brightness.dark),
  (Board.ocean, Brightness.dark),
];

Future<void> _pump(WidgetTester tester, Widget child, {bool reduced = false}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: GameTheme.build(Board.classic, Brightness.light),
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(390, 780),
            disableAnimations: reduced,
          ),
          child: Material(child: SingleChildScrollView(child: child)),
        ),
      ),
    );

void main() {
  setUpAll(loadGameFonts);

  for (final MapEntry(key: name, value: (widget, height)) in _samples.entries) {
    for (final (board, mode) in _sets) {
      testWidgets('$name on ${board.name} ${mode.name} matches the web', (
        tester,
      ) async {
        final diff = await diffAgainstWeb(
          tester,
          child: SizedBox(width: 300, child: widget),
          board: board,
          mode: mode,
          size: Size(340, height),
          viewHeight: 780,
          reference:
              'test/fixtures/components/${name}__${board.name}_${mode.name}.png',
        );
        // These are nearly all text, whose baselines Chrome and Flutter round
        // to different whole pixels, so a little more shows than elsewhere.
        expect(diff.over, lessThan(.03), reason: '$diff');
        expect(diff.mean, lessThan(4), reason: '$diff');
      });
    }
  }

  double headlineOpacity(WidgetTester tester) => tester
      .widget<Opacity>(
        find
            .ancestor(of: find.text('Victory!'), matching: find.byType(Opacity))
            .first,
      )
      .opacity;

  testWidgets('the banner plays its entrance once', (tester) async {
    await _pump(tester, _win(enter: true));
    expect(headlineOpacity(tester), 0);
    await tester.pumpAndSettle();
    expect(headlineOpacity(tester), 1);
    await _pump(tester, _win(enter: true));
    expect(headlineOpacity(tester), 1);
  });

  testWidgets('with large text the tag leaves room for the names', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      MediaQuery.withClampedTextScaling(
        minScaleFactor: 2,
        child: SingleChildScrollView(child: _win()),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.byType(ResultTag)).dy,
      greaterThan(tester.getBottomLeft(find.text('Friday night')).dy),
    );
  });

  testWidgets('with reduced motion the banner is just there', (tester) async {
    await _pump(tester, _win(enter: true), reduced: true);
    expect(headlineOpacity(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('someone who left first gets no crown', (tester) async {
    await _pump(
      tester,
      Podium(players: [_player('Sara', _sara, 1, '9', forfeit: true)]),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is CrownPainter,
      ),
      findsNothing,
    );
  });

  testWidgets('the podium reads out each player', (tester) async {
    await _pump(tester, Podium(players: [_player('Sara', _sara, 1, '9')]));
    expect(find.bySemanticsLabel('1st, Sara, 9 points'), findsOneWidget);
  });

  testWidgets('loading rewards pulse, and hold still with reduced motion', (
    tester,
  ) async {
    await _pump(tester, const RewardsCard.loading(title: 'Rewards'));
    expect(tester.hasRunningAnimations, isTrue);
    await _pump(
      tester,
      const RewardsCard.loading(title: 'Rewards'),
      reduced: true,
    );
    // Would time out if the pulse were still going.
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
