import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

List<DiceResult> _resultsOf(GameRecordPlayer player) => [
  for (final result in player.results)
    DiceResult.fromMap((result! as Map).cast()),
];

/// How [player] rolled, throw by throw.
PlayerCard doubleSixCard(
  GameRecord record,
  GameRecordPlayer player,
  AppLocalizations words,
) {
  final results = _resultsOf(player);
  final throws = [for (final result in results) ...result.throws];
  final dice = (record.rules as DoubleSixRules).dice;
  final best = results.fold(0, (b, r) => r.value > b ? r.value : b);
  final average = results.isEmpty ? 0.0 : player.score / results.length;
  final chains = results.where((r) => r.throws.length > 1).length;
  final sixes = throws.where((t) => t.isAllSixes).length;
  final cancelled = results.where((r) => r.isCancelled).length;
  return (
    title: words.cardThrows,
    stats: [
      ('$best', words.cardBestRoll),
      (average.toStringAsFixed(1), words.cardAverage),
      ('$chains', words.cardChains),
      ('$sixes', dice == 1 ? words.cardSixes : words.cardDoubleSixes),
      ('$cancelled', words.cardCancelled),
      ('${throws.length}', words.cardDiceThrows),
    ],
    lines: [
      for (final (at, result) in results.indexed)
        CardLine(
          lead: result.superOver > 0 ? words.superOver : '${at + 1}',
          steps: [for (final dice in result.throws) dice.join('+')],
          value: '${result.value}',
          note: result.isCancelled
              ? words.cardCancelled
              : result.throws.length > 1
              ? words.cardChainOf('${result.throws.length}')
              : null,
          tone: _toneOf(result),
        ),
    ],
  );
}

CardTone _toneOf(DiceResult result) => result.isCancelled
    ? CardTone.bad
    : result.throws.length > 1
    ? CardTone.good
    : CardTone.plain;

/// Every roll of everyone side by side: the rolls of the game, then those of
/// each super over.
CardRounds doubleSixRounds(GameRecord record, AppLocalizations words) {
  final all = [for (final player in record.players) _resultsOf(player)];
  List<DiceResult> of(List<DiceResult> results, int superOver) => [
    ...results.where((result) => result.superOver == superOver),
  ];
  final rolls = all.fold(0, (most, results) {
    final count = of(results, 0).length;
    return count > most ? count : most;
  });
  final superOvers = all
      .expand((results) => results)
      .fold(0, (most, r) => r.superOver > most ? r.superOver : most);
  (String, CardTone) cell(DiceResult? result) => result == null
      ? ('–', CardTone.plain)
      : ('${result.value}', _toneOf(result));
  return (
    title: words.cardRollByRoll,
    corner: words.roll,
    goodMeans: words.cardChain,
    badMeans: words.cardCancelled,
    rows: [
      for (var roll = 0; roll < rolls; roll++)
        (
          '${roll + 1}',
          [
            for (final results in all)
              cell(of(results, 0).elementAtOrNull(roll)),
          ],
        ),
      for (var over = 1; over <= superOvers; over++)
        (
          superOvers > 1 ? '${words.superOver} $over' : words.superOver,
          [for (final results in all) cell(of(results, over).firstOrNull)],
        ),
    ],
  );
}
