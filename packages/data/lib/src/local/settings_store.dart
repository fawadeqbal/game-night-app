import 'package:gn_data/src/local/local_database.dart';
import 'package:gn_domain/gn_domain.dart';

/// [LocalSettings] in the local database.
final class SettingsStore implements LocalSettings {
  const SettingsStore(this._database);

  final LocalDatabase _database;

  @override
  Future<Map<String, String>> all() async => {
    for (final setting in await _database.select(_database.settings).get())
      setting.name: setting.value,
  };

  @override
  Stream<String?> watch(String name) =>
      (_database.select(_database.settings)..where((s) => s.name.equals(name)))
          .map((setting) => setting.value)
          .watchSingleOrNull();

  @override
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
