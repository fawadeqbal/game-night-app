/// Runs every repository against a real local Supabase with the production
/// schema, so a change on the server that would break this app fails here
/// first. Run with `tool/contract_tests.sh`.
@Timeout(Duration(minutes: 2))
library;

import 'dart:io';

import 'package:test/test.dart';

import 'account.dart';
import 'cards.dart';
import 'harness.dart';
import 'live.dart';
import 'player.dart';
import 'referee.dart';
import 'rooms.dart';
import 'social.dart';
import 'support.dart';

void main() {
  group('rooms', roomContracts);
  group('the same referee', refereeContracts);
  group('cards', cardContracts);
  group('player', playerContracts);
  group('social', socialContracts);
  group('support', supportContracts);
  group('account', accountContracts);
  group(
    'live',
    liveContracts,
    skip: Stack.hasRealtime ? null : 'this stack has no realtime server',
  );

  // Last, once everything above has run.
  test('every function the app calls was called', () {
    final source = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => file.readAsStringSync())
        .join();
    final names =
        RegExp(
            r"(?:rpc(?:<[^(]*>)?|run|kept|_run|_play|_change|_collect|_people|_forPlayers)\(\s*'(\w+)'",
          ).allMatches(source).map((match) => match[1]!).toSet()
          // Kept answers that come from tables.
          ..removeAll({
            'game_invites',
            'tournaments',
            'season_rules',
            'emote_sets',
          });
    expect(names.length, greaterThan(100));
    expect(names.difference(Stack.called), isEmpty);
  });
}
