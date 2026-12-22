/// Links to send to friends. The website behind them shows what it is about,
/// and hands over to the app or the web app.
abstract final class InviteLink {
  static const site = 'https://play.fawadiqbal.dev';

  /// Straight into a room.
  static String room(String code) => '$site/join/$code/';

  /// The scorecard of a finished game.
  static String game(String id) => '$site/game/$id/';
}
