/// The link that brings a friend straight into a room. The website behind it
/// shows who sent it, and hands over to the app or the web app.
abstract final class InviteLink {
  static const site = 'https://play.fawadiqbal.dev';

  static String room(String code) => '$site/join/$code/';
}
