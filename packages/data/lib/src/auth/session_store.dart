/// Keeps the session between runs. The app uses the phone's secure storage;
/// tests use [MemorySessionStore].
abstract interface class SessionStore {
  Future<String?> read();
  Future<void> write(String session);
  Future<void> clear();
}

final class MemorySessionStore implements SessionStore {
  MemorySessionStore([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String session) async => value = session;

  @override
  Future<void> clear() async => value = null;
}
