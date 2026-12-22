/// Links to send to friends. The website behind them shows what it is about,
/// and hands over to the app or the web app.
abstract final class InviteLink {
  static const site = 'https://play.fawadiqbal.dev';

  static const _place = 'place';

  /// Straight into a room. With a [place], into that seat of a team game, if
  /// it is still free.
  static String room(String code, {int? place}) =>
      '$site/join/$code/${place == null ? '' : '?$_place=$place'}';

  /// The seat in a link made by [room].
  static int? placeIn(Uri link) =>
      int.tryParse(link.queryParameters[_place] ?? '');

  /// To sign up for a tournament.
  static String tournament(String code) => '$site/t/$code/';

  /// Into a club.
  static String club(String code) => '$site/club/$code/';

  /// To become friends with whoever has this friend code.
  static String friend(String code) => '$site/add/$code/';

  /// To start playing with this player's code, for rewards to both.
  static String referral(String code) => '$site/invite/$code/';

  static final _friend = RegExp('/add/([A-Za-z0-9]+)');

  /// The friend code in [text] when it is such a link, or [text] itself.
  static String friendCodeIn(String text) =>
      _friend.firstMatch(text)?[1] ?? text;

  static final _referral = RegExp('/(?:invite|r)/([A-Za-z0-9]+)');

  /// The invite code in [text] when it is such a link, or [text] itself.
  static String referralCodeIn(String text) =>
      _referral.firstMatch(text)?[1] ?? text;

  /// The scorecard of a finished game.
  static String game(String id) => '$site/game/$id/';
}
