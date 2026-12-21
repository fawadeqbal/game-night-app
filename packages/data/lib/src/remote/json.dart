/// Small readers for server JSON. They throw on a surprise, and `Backend`
/// turns that into a failure.
library;

typedef Json = Map<String, Object?>;

Json asJson(Object? value) => (value! as Map).cast<String, Object?>();

Json? asJsonOrNull(Object? value) => value == null ? null : asJson(value);

/// A list of rows. Null means none, which is what `jsonb_agg` gives for no rows.
List<T> asList<T>(Object? value, T Function(Json row) read) => [
  for (final row in (value as List?) ?? const <Object?>[]) read(asJson(row)),
];

/// A list of plain values.
List<T> asValues<T>(Object? value) => [
  ...((value as List?) ?? const []).cast<T>(),
];
