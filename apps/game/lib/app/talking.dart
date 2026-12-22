import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Who is talking in voice now, by their ids. Their pictures get a green ring
/// wherever they are.
final talkingProvider = NotifierProvider<Talking, Set<String>>(Talking.new);

final class Talking extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  // ignore: use_setters_to_change_properties, a notifier's own state.
  void show(Set<String> userIds) {
    if (!setEquals(state, userIds)) state = userIds;
  }
}
