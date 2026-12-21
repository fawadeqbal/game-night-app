import 'package:gn_core/gn_core.dart';

/// Actions that show at once and reach the server when there is a connection:
/// wearing a look, reading the inbox, asking to be friends. Never anything
/// with coins or a move in a game.
abstract interface class Outbox {
  /// How many are waiting to be sent.
  Stream<int> watchWaiting();

  /// Actions the server said no to. What they changed on this phone is undone.
  Stream<RefusedAction> get refused;
}

final class RefusedAction {
  const RefusedAction(this.action, this.failure);

  /// The name of the server function.
  final String action;
  final Failure failure;
}
