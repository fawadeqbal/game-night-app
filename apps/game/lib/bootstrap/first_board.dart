import 'package:gn_domain/gn_domain.dart';

/// Set once the red board is forgotten. What is kept later counts.
const _done = 'red_board_forgotten';

/// Forgets, once, a red board kept by a version in which everyone began with
/// it. It would go on colouring the sign-in page for someone who never chose
/// it. Whoever did choose it gets it back with the rest of their looks.
Future<void> forgetFirstBoard(LocalSettings settings) async {
  final kept = await settings.all();
  if (kept.containsKey(_done)) return;
  if (kept['board'] == 'classic') await settings.set('board', null);
  await settings.set(_done, 'yes');
}
