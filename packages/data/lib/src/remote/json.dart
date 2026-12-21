/// Small readers for server JSON. They throw on a surprise, and `Backend`
/// turns that into a failure.
library;

import 'package:gn_domain/gn_domain.dart' show GameKind;

typedef Json = Map<String, Object?>;

Json asJson(Object? value) => (value! as Map).cast<String, Object?>();

Json? asJsonOrNull(Object? value) => value == null ? null : asJson(value);

/// A list of rows. Null means none, which is what `jsonb_agg` gives for no
/// rows. [where] leaves rows out before they are read.
List<T> asList<T>(
  Object? value,
  T Function(Json row) read, {
  bool Function(Json row)? where,
}) => [
  for (final item in (value as List?) ?? const <Object?>[])
    if (asJson(item) case final row when where?.call(row) ?? true) read(row),
];

/// A list of plain values.
List<T> asValues<T>(Object? value) => [
  ...((value as List?) ?? const <Object?>[]).cast<T>(),
];

extension ReadJson on Json {
  /// A whole number. Missing or null is 0, as the server's sums are.
  int integer(String key) => (this[key] as num?)?.toInt() ?? 0;

  String text(String key) => this[key]! as String;

  String? textOrNull(String key) => this[key] as String?;

  /// A yes or no. Missing or null is no.
  bool flag(String key) => this[key] as bool? ?? false;

  DateTime time(String key) => DateTime.parse(this[key]! as String).toUtc();

  DateTime? timeOrNull(String key) => this[key] == null ? null : time(key);
}

/// Whether this version of the app knows the row's game. Lists leave the
/// others out, so a new game on the server never empties an older app's list.
bool knowsGame(Json row) => GameKind.fromId('${row['game']}') != null;

/// The row's game. Throws for one this version of the app doesn't have.
GameKind gameOf(Json row) =>
    GameKind.fromId(row.text('game')) ??
    (throw FormatException('Unknown game ${row['game']}'));
