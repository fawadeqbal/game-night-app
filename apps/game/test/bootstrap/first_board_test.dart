import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/bootstrap/first_board.dart';
import 'package:gn_domain/gn_domain.dart';

void main() {
  test('the red everyone began with is forgotten, only once', () async {
    final settings = _Settings({'board': 'classic', 'mode': 'dark'});
    await forgetFirstBoard(settings);
    expect(settings.saved, isNot(contains('board')));
    expect(settings.saved['mode'], 'dark');

    await settings.set('board', 'classic');
    await forgetFirstBoard(settings);
    expect(settings.saved['board'], 'classic');
  });

  test('a board that was chosen stays', () async {
    final settings = _Settings({'board': 'royal'});
    await forgetFirstBoard(settings);
    expect(settings.saved['board'], 'royal');
  });
}

final class _Settings extends Fake implements LocalSettings {
  _Settings(this.saved);

  final Map<String, String> saved;

  @override
  Future<Map<String, String>> all() async => {...saved};

  @override
  Future<void> set(String name, String? value) async =>
      value == null ? saved.remove(name) : saved[name] = value;
}
