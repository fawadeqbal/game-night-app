/// Where a table may be on the local network.
typedef NetworkSpot = ({List<String> addresses, int port});

/// What the phone itself has to do on the local network: put a table's
/// address up (Bonjour, or NSD on Android) and find those of others.
abstract interface class LocalNetwork {
  /// Puts [name] up. The answer takes it down again.
  Future<Future<void> Function()> show(String name, {required int port});

  /// Everything that is up, now and whenever that changes.
  Stream<List<NetworkSpot>> find();

  /// The address of the router. With a hotspot that is the phone that shares
  /// it, which is often the one with the table.
  Future<String?> router();

  /// Does [work] with its connections going over the Wi-Fi. Android else takes
  /// mobile data when that Wi-Fi has no internet, and reaches nobody on it.
  Future<T> overWifi<T>(Future<T> Function() work);
}
