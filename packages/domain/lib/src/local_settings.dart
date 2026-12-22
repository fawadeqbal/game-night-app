/// Choices kept on this phone, as text by name. They stay when the player
/// signs out.
abstract interface class LocalSettings {
  /// Everything saved, for the start of the app.
  Future<Map<String, String>> all();

  Stream<String?> watch(String name);

  /// Null goes back to the default.
  Future<void> set(String name, String? value);
}
