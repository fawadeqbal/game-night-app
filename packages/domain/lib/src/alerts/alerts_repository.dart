import 'package:gn_core/gn_core.dart';
import 'package:meta/meta.dart';

/// Where a browser takes notifications: its push service's address, and the
/// two keys they are locked with so only this browser can read them.
@immutable
final class AlertAddress {
  const AlertAddress({
    required this.endpoint,
    required this.publicKey,
    required this.secret,
  });

  final String endpoint;
  final String publicKey;
  final String secret;
}

/// Where the server sends the player's notifications.
abstract interface class AlertsRepository {
  /// From now on the player who is signed in gets them at [address]. Whoever
  /// had them there before does not any more.
  Future<Result<void>> save(AlertAddress address);

  Future<Result<void>> remove(AlertAddress address);
}
