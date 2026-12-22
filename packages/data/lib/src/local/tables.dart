import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:gn_data/src/remote/json.dart';

/// Keeps what the server sent just as it was sent. The mappers that read an
/// answer from the server then also read it from here, so there is one way to
/// read each thing and no second model to keep in step.
class JsonText extends TypeConverter<Object?, String> {
  const JsonText();

  @override
  Object? fromSql(String fromDb) => jsonDecode(fromDb);

  @override
  String toSql(Object? value) => jsonEncode(value);
}

class JsonListText extends TypeConverter<List<Object?>, String> {
  const JsonListText();

  @override
  List<Object?> fromSql(String fromDb) => asValues(jsonDecode(fromDb));

  @override
  String toSql(List<Object?> value) => jsonEncode(value);
}

class JsonObjectText extends TypeConverter<Json, String> {
  const JsonObjectText();

  @override
  Json fromSql(String fromDb) => asJson(jsonDecode(fromDb));

  @override
  String toSql(Json value) => jsonEncode(value);
}

// Copies of what the server has. They can be thrown away at any time.

/// Whole answers, by name: the profile, wallet balance, owned items,
/// catalogue, friends and settings from the admin panel.
@DataClassName('SavedDocument')
class Documents extends Table {
  TextColumn get name => text()();
  TextColumn get body => text().map(const JsonText())();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

/// Finished games.
@DataClassName('SavedGame')
class Games extends Table {
  TextColumn get id => text()();
  DateTimeColumn get finishedAt => dateTime()();
  TextColumn get body => text().map(const JsonObjectText())();

  /// The replay, once it has been opened, with when it last was.
  TextColumn get moves => text().map(const JsonListText()).nullable()();
  DateTimeColumn get movesOpenedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SavedWalletEntry')
class WalletEntries extends Table {
  IntColumn get id => integer()();
  TextColumn get body => text().map(const JsonObjectText())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('SavedNotification')
class Notifications extends Table {
  IntColumn get id => integer()();
  TextColumn get category => text()();

  /// Kept apart from [body], because reading it on this phone changes it here
  /// first.
  BoolColumn get read => boolean()();

  /// Put away on this phone. The server leaves these out.
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();
  TextColumn get body => text().map(const JsonObjectText())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// How far each kind of data has been copied.
@DataClassName('SyncMark')
class SyncState extends Table {
  TextColumn get name => text()();
  DateTimeColumn get syncedAt => dateTime()();

  /// Where to go on from, in whatever form that data uses.
  TextColumn get cursor => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

// Only on this phone. An upgrade must keep these.

/// Choices made on this phone: board, light or dark, language, sound.
@DataClassName('SavedSetting')
class Settings extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

/// Actions taken without a connection, waiting to be sent in order.
@DataClassName('OutboxEntry')
class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Made on the phone, so the server applies an action once however often it
  /// is sent.
  TextColumn get requestId => text().unique()();
  TextColumn get action => text()();
  TextColumn get params => text().map(const JsonObjectText())();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
}
