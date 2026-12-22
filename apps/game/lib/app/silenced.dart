import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:gn_domain/gn_domain.dart';

/// Players muted on this phone: their names by their ids.
final mutedProvider = NotifierProvider<MutedNotifier, Map<String, String>>(
  MutedNotifier.new,
);

final class MutedNotifier extends Notifier<Map<String, String>> {
  static const _setting = 'muted';

  @override
  Map<String, String> build() {
    final saved = ref.watch(settingsProvider.select((all) => all[_setting]));
    if (saved == null) return const {};
    try {
      return Map<String, String>.from(jsonDecode(saved) as Map);
    } on Object {
      // Kept by another version of the app.
      return const {};
    }
  }

  void mute(String userId, String name) => _save({...state, userId: name});

  void unmute(String userId) => _save({...state}..remove(userId));

  void _save(Map<String, String> muted) => ref
      .read(settingsProvider.notifier)
      .set(_setting, muted.isEmpty ? null : jsonEncode(muted));
}

/// Whose messages, emoji and stickers stay away: the muted and the blocked.
final silencedProvider = Provider<Set<String>>(
  (ref) => {
    ...ref.watch(mutedProvider).keys,
    for (final person in ref.watch(blockedProvider).value ?? const <Person>[])
      person.userId,
  },
);

final isBlockedProvider = Provider.autoDispose.family<bool, String>(
  (ref, userId) =>
      ref.watch(blockedProvider).value?.any((p) => p.userId == userId) ?? false,
);
