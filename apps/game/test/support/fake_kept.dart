import 'dart:async';

import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// A value with everyone who watches it, now and after each change.
final class Watched<T> {
  Watched(this._value);

  T _value;
  final _changes = StreamController<T>.broadcast(sync: true);

  T get value => _value;
  set value(T next) {
    _value = next;
    _changes.add(next);
  }

  Stream<T> watch() => Stream.multi((listener) {
    listener.add(_value);
    final changes = _changes.stream.listen(listener.add);
    listener.onCancel = changes.cancel;
  });
}

/// What a test puts in [value], as the copy on the phone. [load] brings
/// [answer].
final class FakeKept<T> implements Kept<T> {
  FakeKept([T? value]) : _copy = Watched(_at(value));

  final Watched<Copy<T>?> _copy;
  Result<T>? answer;
  int loads = 0;

  static Copy<T>? _at<T>(T? value) =>
      value == null ? null : Copy(value, at: DateTime(2026, 12, 22));

  /// Null for no copy. What is known to be nothing comes from an [answer].
  T? get value => _copy.value?.value;
  set value(T? value) => _copy.value = _at(value);

  @override
  Copy<T>? get atHand => _copy.value;

  @override
  Stream<Copy<T>?> watch() => _copy.watch();

  @override
  Future<Result<T>> load() async {
    loads++;
    final result = answer ?? const Err(NetworkFailure());
    if (result case Ok(value: final answered)) {
      _copy.value = Copy(answered, at: DateTime(2026, 12, 22));
    }
    return result;
  }
}
