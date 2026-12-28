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

  /// To a table on a phone nearby. It works without the internet: only the app
  /// understands it, and looks for the table with this [id].
  static String nearby(String id, String code) => '$site/nearby/$code.$id/';

  /// The table and its code in the end of a link made by [nearby].
  static ({String id, String code})? nearbyIn(String end) =>
      switch (end.split('.')) {
        [final code, final id] when code.isNotEmpty && id.isNotEmpty => (
          id: id,
          code: code,
        ),
        _ => null,
      };

  static final _hosts = {Uri.parse(site).host, 'gamenight.fawadiqbal.dev'};

  /// Whether [link] leads into the game, and not to some other website.
  static bool isOurs(Uri link) =>
      link.isScheme('https') && _hosts.contains(link.host);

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

  /// The shot of the day. Straight into the game, where someone new can play
  /// it at once.
  static const dailyShot = 'https://gamenight.fawadiqbal.dev/#/shot';

  /// The scorecard of a finished game.
  static String game(String id) => '$site/game/$id/';
}
