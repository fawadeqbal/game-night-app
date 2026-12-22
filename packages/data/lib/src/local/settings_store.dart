import 'package:gn_data/src/local/local_database.dart';

/// Choices kept on this phone, as text by name.
final class SettingsStore {
  const SettingsStore(this._database);

  final LocalDatabase _database;

  /// Everything saved, for the start of the app.
  Future<Map<String, String>> all() async => {
    for (final setting in await _database.select(_database.settings).get())
      setting.name: setting.value,
  };

  Stream<String?> watch(String name) =>
      (_database.select(_database.settings)..where((s) => s.name.equals(name)))
          .map((setting) => setting.value)
          .watchSingleOrNull();

  /// Null goes back to the default.
  Future<void> set(String name, String? value) => value == null
      ? (_database.delete(
          _database.settings,
        )..where((s) => s.name.equals(name))).go()
      : _database
            .into(_database.settings)
            .insertOnConflictUpdate(
              SettingsCompanion.insert(name: name, value: value),
            );
}
