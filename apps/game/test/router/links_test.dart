import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/links.dart';

void main() {
  const site = 'https://gamenight.fawadiqbal.dev';
  const cases = {
    '$site/': '/',
    '$site/#/room/ABC123': '/room/ABC123',
    '$site/index.html#/activities/daily': '/activities/daily',
    '$site/room/ABC123': '/room/ABC123',
    '$site/invite/K7': '/r/K7',
    'https://play.fawadiqbal.dev/join/ABC123/': '/join/ABC123',
    'https://play.fawadiqbal.dev/join/ABC123/?place=2': '/join/ABC123-2',
    'https://play.fawadiqbal.dev/t/ABC123/': '/t/ABC123',
    'https://play.fawadiqbal.dev/nearby/K7QX.lx2a9/': '/nearby/K7QX.lx2a9',
    '$site/#/join/ABC123': '/join/ABC123',
    '$site/#/shot': '/shot',
    '/invite': '/invite',
    '$site/club/WOLVES': '/cj/WOLVES',
    '/club/6f1c2a1e-0000-4000-8000-000000000000':
        '/club/6f1c2a1e-0000-4000-8000-000000000000',
    '/daily': '/activities/daily',
    '/clip/42': '/clip/42',
    '/quick/ranked': '/ranked',
    '/quick/ludo': '/quick/ludo',
    '/friends/extra': '/friends',
    '/nothing/here': '/',
    '$site/#broken': '/',
  };
  cases.forEach((link, location) {
    test('$link opens $location', () {
      expect(locationFromLink(Uri.parse(link)), location);
    });
  });

  test('an address of the app stays as it is', () {
    for (final screen in AppScreen.values) {
      expect(locationFromLink(Uri.parse(screen.path)), screen.path);
    }
  });

  test('tabs are one screen, arguments are not', () {
    expect(AppScreen.keyOf('/activities/daily'), '/activities');
    expect(AppScreen.keyOf('/room/abc'), AppScreen.keyOf('/room/ABC'));
    expect(AppScreen.keyOf('/room/abc'), isNot(AppScreen.keyOf('/room/xyz')));
  });
}
