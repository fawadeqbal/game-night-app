import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

List<ArcheryArrow> archeryArrowsOf(List<Object?> results) => [
  for (final one in results) ArcheryArrow.fromMap((one! as Map).cast()),
];

CardTone _toneOf(ArcheryArrow arrow) => arrow.points >= 9
    ? CardTone.good
    : arrow.points == 0 && !arrow.isDecider
    ? CardTone.bad
    : CardTone.plain;

/// Every arrow of [player], with how far away the target was.
PlayerCard archeryCard(GameRecordPlayer player, AppLocalizations words) {
  final arrows = archeryArrowsOf(player.results);
  final counted = arrows.where((one) => !one.isDecider).toList();
  final sum = counted.fold(0, (sum, one) => sum + one.points);
  return (
    title: words.arcArrows,
    stats: [
      ('${counted.length}', words.arcArrowCount),
      ('${counted.where((one) => one.points == 10).length}', words.arcTens),
      (
        counted.isEmpty ? '–' : (sum / counted.length).toStringAsFixed(1),
        words.arcAverage,
      ),
    ],
    lines: [
      for (final (at, arrow) in arrows.indexed)
        CardLine(
          lead: '${at + 1}',
          steps: [words.arcMetres('${arrow.distance}')],
          value: arrow.isDecider ? null : '${arrow.points}',
          note: arrow.isAuto
              ? words.arcLate
              : arrow.isDecider
              ? words.arcDecider
              : arrow.isInner
              ? words.arcCentre
              : null,
          tone: _toneOf(arrow),
        ),
    ],
  );
}

/// The points of every round, side by side.
CardRounds archeryRounds(GameRecord record, AppLocalizations words) {
  final all = [
    for (final player in record.players)
      archeryArrowsOf(player.results).where((one) => !one.isDecider).toList(),
  ];
  final rounds = {
    for (final own in all) ...own.map((one) => one.round),
  }.toList()..sort();
  const most = ArcheryState.arrowsInRound * 10;
  return (
    title: words.arcArrows,
    corner: words.ruleRange,
    goodMeans: '${most * 9 ~/ 10}+',
    badMeans: '0',
    rows: [
      for (final round in rounds)
        (
          words.arcMetres(
            '${all.expand((own) => own).firstWhere((one) => one.round == round).distance}',
          ),
          [
            for (final own in all)
              if (own.where((one) => one.round == round) case final arrows
                  when arrows.isNotEmpty)
                switch (arrows.fold(0, (sum, one) => sum + one.points)) {
                  final sum => (
                    '$sum',
                    sum >= most * 9 ~/ 10
                        ? CardTone.good
                        : sum == 0
                        ? CardTone.bad
                        : CardTone.plain,
                  ),
                }
              else
                ('–', CardTone.plain),
          ],
        ),
    ],
  );
}
