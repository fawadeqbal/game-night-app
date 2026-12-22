import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:gn_core/gn_core.dart';

/// Changes that show before the server has them, by what they change.
///
/// This is the one way to do it for anything that needs a connection and can
/// be taken back: being ready in a lobby, a room's rules, ending a search.
/// What may wait for a connection goes through the `Outbox` instead, and
/// coins, rolls and moves only ever show what the server said.
///
/// ```dart
/// final isReady = ref.watch(instantProvider.of((seat, 'ready'), seat.isReady));
/// ref.read(instantProvider.notifier).change((seat, 'ready'), true, save);
/// ```
final instantProvider = NotifierProvider<Instant, Map<Object, Object?>>(
  Instant.new,
);

final class Instant extends Notifier<Map<Object, Object?>> {
  final _latest = <Object, int>{};
  final _saving = <Object, Future<void>>{};

  @override
  Map<Object, Object?> build() {
    ref.watch(accountProvider.select((account) => account?.id));
    return const {};
  }

  /// Shows [value] for [what] now and runs [save]. When that fails, what was
  /// there comes back with a word about why. Says whether it worked.
  ///
  /// [save] ends once the saved value itself has changed, so nothing flickers.
  /// Changing [what] again before it's saved shows and saves only the newest.
  Future<bool> change<T>(
    Object what,
    T value,
    Future<Result<Object?>> Function() save,
  ) async {
    final turn = _latest[what] = (_latest[what] ?? 0) + 1;
    bool isNewest() => ref.mounted && _latest[what] == turn;
    state = {...state, what: value};

    while (_saving[what] != null) {
      await _saving[what];
      if (!isNewest()) return true;
    }
    final result = ref.read(canAskProvider)
        ? await _run(what, save)
        : const Err<Object?>(NetworkFailure('offline'));
    if (!isNewest()) return result.isOk;
    _latest.remove(what);
    state = {
      for (final MapEntry(:key, :value) in state.entries)
        if (key != what) key: value,
    };
    if (result case Err(:final failure)) {
      ref.read(toastsProvider.notifier).showFailure(failure);
    }
    return result.isOk;
  }

  Future<Result<Object?>> _run(
    Object what,
    Future<Result<Object?>> Function() save,
  ) async {
    final saving = save();
    _saving[what] = saving;
    try {
      return await saving;
    } finally {
      _saving.remove(what)?.ignore();
    }
  }
}

extension InstantValue on NotifierProvider<Instant, Map<Object, Object?>> {
  /// [saved], or what the player just made of it.
  ProviderListenable<T> of<T>(Object what, T saved) => select(
    (changes) => changes.containsKey(what) ? changes[what] as T : saved,
  );
}
