import 'package:game_night/features/play/call_break/call_break_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What [player] called in each hand, and what they took.
PlayerCard callBreakCard(GameRecordPlayer player, AppLocalizations words) {
  final hands = callBreakHandsOf(player.results);
  int sum(int Function(CallBreakHand hand) of) =>
      hands.fold(0, (sum, hand) => sum + of(hand));
  return (
    title: words.cardHands,
    stats: [
      (
        '${hands.where((hand) => hand.isMade).length}/${hands.length}',
        words.cardCallsMade,
      ),
      ('${sum((hand) => hand.bid)}', words.cardCalled),
      ('${sum((hand) => hand.won)}', words.cardOwnTricks),
    ],
    lines: [
      for (final (at, hand) in hands.indexed)
        CardLine(
          lead: '${at + 1}',
          steps: [words.cbrSaidShort('${hand.bid}'), words.crdTricks(hand.won)],
          value: words.signed(hand.points),
          tone: hand.isMade ? CardTone.good : CardTone.bad,
        ),
    ],
  );
}

CardRounds callBreakRounds(GameRecord record, AppLocalizations words) {
  final hands = [
    for (final player in record.players) callBreakHandsOf(player.results),
  ];
  final count = hands.fold(
    0,
    (most, one) => one.length > most ? one.length : most,
  );
  return (
    title: words.cardHands,
    corner: words.crdHandLabel,
    goodMeans: words.cbrMade,
    badMeans: words.cbrMissed,
    rows: [
      for (var at = 0; at < count; at++)
        (
          '${at + 1}',
          [
            for (final own in hands)
              switch (own.elementAtOrNull(at)) {
                null => ('–', CardTone.plain),
                final hand => (
                  words.signed(hand.points),
                  hand.isMade ? CardTone.good : CardTone.bad,
                ),
              },
          ],
        ),
    ],
  );
}
