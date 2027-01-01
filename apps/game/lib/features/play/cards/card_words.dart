import 'package:game_night/features/play/cards/card_table.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// Cards as the players read and hear them.
extension CardWords on AppLocalizations {
  String suitName(CardSuit suit) => switch (suit) {
    CardSuit.spades => crdSpades,
    CardSuit.hearts => crdHearts,
    CardSuit.clubs => crdClubs,
    CardSuit.diamonds => crdDiamonds,
  };

  /// For a screen reader: "King", or the number.
  String rankName(int rank) => switch (rank) {
    11 => crdJack,
    12 => crdQueen,
    13 => crdKing,
    PlayingCard.ace => crdAce,
    _ => '$rank',
  };

  /// What was said in Bluff, such as "3 × K",
  /// in that order in Urdu too.
  String claimOf(int count, int rank) =>
      '\u2066$count × ${CardLook.printOf(rank)}\u2069';

  String cardName(PlayingCard card) =>
      crdCardOf(rankName(card.rank), suitName(card.suit));

  /// The clock played for someone: it says so until the next card.
  CardStory? crdLate(PlayTable table) {
    final last = table.view.last;
    if (last == null || last.data['auto'] != true) return null;
    final seat = last.seat;
    // The cards of someone who left play by themselves, and that is no news.
    final player = table.view.snapshot.players
        .where((player) => player.seat == seat)
        .firstOrNull;
    if (player == null) return null;
    return (
      text: table.isMe(player) ? crdAutoYou : crdAuto(player.name),
      tone: StatusTone.warning,
    );
  }
}
