import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_domain/gn_domain.dart';

extension ClubEmblemArt on ClubEmblem {
  /// `EMBLEMS` in the web app.
  String get art => switch (this) {
    ClubEmblem.shield => '🛡️',
    ClubEmblem.crown => '👑',
    ClubEmblem.star => '⭐',
    ClubEmblem.fire => '🔥',
    ClubEmblem.bolt => '⚡',
    ClubEmblem.rocket => '🚀',
    ClubEmblem.lion => '🦁',
    ClubEmblem.eagle => '🦅',
  };
}

extension ClubWords on AppLocalizations {
  String emblemName(ClubEmblem emblem) => switch (emblem) {
    ClubEmblem.shield => emblemShield,
    ClubEmblem.crown => emblemCrown,
    ClubEmblem.star => emblemStar,
    ClubEmblem.fire => emblemFire,
    ClubEmblem.bolt => emblemBolt,
    ClubEmblem.rocket => emblemRocket,
    ClubEmblem.lion => emblemLion,
    ClubEmblem.eagle => emblemEagle,
  };

  /// Under a club's name on its page.
  String clubNote(Club club) => [
    clubMembers(club.members.length),
    clubPointsIn(seasonName(SeasonMonth.parse(club.month)), club.points),
    if (club.place case final place?) clubPlace('$place'),
    if (club.trophies > 0) clubWins(club.trophies),
  ].join(' · ');

  /// How a match between two clubs stands, for the club [clubId].
  String clubEventState(
    ClubEvent event,
    String clubId,
  ) => switch (event.status) {
    TournamentStatus.registration => clubEventOpen,
    TournamentStatus.playing => clubEventPlayed,
    TournamentStatus.finished when event.winnerClubId == clubId => clubEventWon,
    TournamentStatus.finished when event.winnerClubId != null => clubEventLost,
    TournamentStatus.finished => clubEventDraw,
  };
}
