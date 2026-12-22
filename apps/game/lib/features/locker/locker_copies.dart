import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_domain/gn_domain.dart';

/// What everything costs.
final pricesProvider = copyProvider((services) => services.store.prices());

/// The looks of a kind, and how the player stands with each. Null until the
/// player's things are known.
final Provider<List<LockerLook>?> Function(LookKind kind) lockerProvider =
    Provider.autoDispose.family<List<LockerLook>?, LookKind>((ref, kind) {
      final progress = ref.watch(progressProvider).value?.value;
      if (progress == null) return null;
      return kind.forPlayer(progress, ref.watch(pricesProvider).value);
    }).call;
