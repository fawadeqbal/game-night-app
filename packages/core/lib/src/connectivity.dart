/// Whether the phone has a connection. One place for it, so the offline
/// banner, the sync and the waiting actions always agree.
abstract interface class Connectivity {
  bool get isOnline;

  /// [isOnline] now and every time it changes.
  Stream<bool> watch();
}
