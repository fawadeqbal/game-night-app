import 'package:gn_core/gn_core.dart';

/// Something the server knows and the phone keeps a copy of. Screens show
/// [watch], so they open at once and work without a connection.
abstract interface class Kept<T> {
  /// The copy, when it can be had without waiting: a screen that opens shows
  /// it in its first picture. [watch] follows with what is true now.
  Copy<T>? get atHand;

  /// The copy now and after every change. Null while there is none yet.
  Stream<Copy<T>?> watch();

  /// Asks the server and puts the answer in the copy.
  Future<Result<T>> load();
}

/// A [value] as the server had it [at] that time.
final class Copy<T> {
  const Copy(this.value, {required this.at});

  final T value;
  final DateTime at;
}
