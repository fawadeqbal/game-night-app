import 'package:game_night/features/play/cards/card_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// Every hand as [player]'s team saw it.
PlayerCard rungCard(GameRecordPlayer player, AppLocalizations words) {
  final hands = RungHand.listOf(player.results);
  final team = RungState.teamOf(player.seat);
  final won = hands.where((hand) => hand.winner == team).length;
  return (
    title: words.cardHands,
    stats: [
      ('${hands.fold(0, (sum, hand) => sum + hand.own)}', words.cardOwnTricks),
      ('$won/${hands.length}', words.cardHandsWon),
      (
        '${hands.where((hand) => hand.winner == team && hand.isKot).length}',
        words.rngKot,
      ),
    ],
    lines: [
      for (final (at, hand) in hands.indexed)
        CardLine(
          lead: '${at + 1}',
          steps: [
            words.rngIs(words.suitName(hand.trumps)),
            crdScore(hand.won[team], hand.won[1 - team]),
          ],
          value: hand.winner == team ? '+${hand.points[team]}' : null,
          note: [
            if (hand.caller == player.seat) words.rngCalledIt,
            words.crdOwnTricks(hand.own),
          ].join(' · '),
          tone: hand.winner == team ? CardTone.good : CardTone.plain,
        ),
    ],
  );
}

/// Two numbers that stand against each other.
String crdScore(int mine, int theirs) => '$mine : $theirs';

/// Each hand's points, when there was more than one.
CardRounds? rungRounds(GameRecord record, AppLocalizations words) {
  final hands = [
    for (final player in record.players) RungHand.listOf(player.results),
  ];
  final count = hands.fold(
    0,
    (most, one) => one.length > most ? one.length : most,
  );
  if (count < 2) return null;
  return (
    title: words.cardHands,
    corner: words.crdHandLabel,
    goodMeans: words.cardHandWon,
    badMeans: '',
    rows: [
      for (var at = 0; at < count; at++)
        (
          '${at + 1}',
          [
            for (final (index, player) in record.players.indexed)
              switch (hands[index].elementAtOrNull(at)) {
                null => ('–', CardTone.plain),
                final hand => (
                  '${hand.points[RungState.teamOf(player.seat)]}',
                  hand.winner == RungState.teamOf(player.seat)
                      ? CardTone.good
                      : CardTone.plain,
                ),
              },
          ],
        ),
    ],
  );
}
