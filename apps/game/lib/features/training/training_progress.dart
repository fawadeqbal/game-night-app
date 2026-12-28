import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The best solution of each challenge that was solved on this phone. They
/// stay when the app closes or the connection is gone, so a star is never
/// lost.
final trainingSolutionsProvider =
    NotifierProvider<TrainingSolutions, Map<String, List<CarromShot>>>(
      TrainingSolutions.new,
    );

final class TrainingSolutions extends Notifier<Map<String, List<CarromShot>>> {
  /// One for each player, because choices stay when a player signs out.
  static String settingOf(String player) => 'training_$player';

  @override
  Map<String, List<CarromShot>> build() {
    final player = ref.watch(accountProvider.select((account) => account?.id));
    if (player == null) return const {};
    return _read(
      ref.watch(settingsProvider.select((all) => all[settingOf(player)])),
    );
  }

  static Map<String, List<CarromShot>> _read(String? saved) {
    if (saved == null) return const {};
    try {
      return {
        for (final MapEntry(:key, :value) in (jsonDecode(saved) as Map).entries)
          key as String: [
            for (final shot in value as List)
              CarromShot.fromMap((shot as Map).cast()),
          ],
      };
    } on Object {
      // From another version of the app.
      return const {};
    }
  }

  /// Keeps [shots] when they are the best so far.
  void add(CarromLesson lesson, List<CarromShot> shots) {
    final best = state[lesson.id];
    if (best != null && best.length <= shots.length) return;
    _write({...state, lesson.id: shots});
  }

  /// The server doesn't count it.
  void drop(String challenge) => _write({
    for (final MapEntry(:key, :value) in state.entries)
      if (key != challenge) key: value,
  });

  void _write(Map<String, List<CarromShot>> solutions) {
    final player = ref.read(accountProvider)?.id;
    if (player == null) return;
    ref
        .read(settingsProvider.notifier)
        .set(
          settingOf(player),
          jsonEncode({
            for (final MapEntry(:key, :value) in solutions.entries)
              key: [for (final shot in value) shot.toMap()],
          }),
        );
  }

  static int starsOf(String challenge, List<CarromShot> shots) =>
      CarromLessons.byId(challenge)?.starsFor(shots.length) ?? 0;
}

final CopyProvider<Training> _copyProvider = copyProvider<Training>(
  (services) => services.training.mine(),
);

/// What the player has reached: what the server counted, and what it hasn't
/// heard of yet.
final trainingProvider = Provider.autoDispose<Training>((ref) {
  // Until the server says what a stage pays.
  const usualPrizes = [100, 200, 300];
  final counted = ref.watch(_copyProvider).value ?? const Training();
  final solved = ref.watch(trainingSolutionsProvider);
  final stars = {...counted.stars};
  for (final MapEntry(key: id, value: shots) in solved.entries) {
    stars[id] = math.max(stars[id] ?? 0, TrainingSolutions.starsOf(id, shots));
  }
  return Training(
    stars: stars,
    paid: counted.paid,
    prizes: counted.prizes.isEmpty ? usualPrizes : counted.prizes,
  );
});

/// How far a player is in one stage.
extension StageProgress on Training {
  int starsIn(int stage) =>
      CarromLessons.of(stage)
          .fold(0, (sum, lesson) => sum + (stars[lesson.id] ?? 0));

  bool isDone(int stage) =>
      CarromLessons.of(stage).every((lesson) => stars.containsKey(lesson.id));

  /// How many stars of the stage before it are still missing.
  int starsToOpen(int stage) => stage == 1
      ? 0
      : math.max(0, CarromLessons.starsToOpen - starsIn(stage - 1));

  bool isOpen(int stage) => starsToOpen(stage) == 0;

  /// It is done, and the server doesn't know yet.
  bool isOwed(int stage) => isDone(stage) && !paid.containsKey(stage);

  /// The first one that isn't solved, or else the first that can be done
  /// better, of the stages that are open. Null when there is nothing left to
  /// do.
  CarromLesson? get next {
    final open = CarromLessons.all.where((lesson) => isOpen(lesson.stage));
    return open.where((lesson) => !stars.containsKey(lesson.id)).firstOrNull ??
        open
            .where((lesson) => stars[lesson.id]! < CarromLesson.mostStars)
            .firstOrNull;
  }
}

/// A prize that was just paid. The [number] tells two apart.
typedef TrainingPrize = ({int number, int stage, int coins});

/// Tells the server about solved challenges as soon as there is a connection.
/// Its value is the last prize that this paid.
final trainingSenderProvider = NotifierProvider<TrainingSender, TrainingPrize?>(
  TrainingSender.new,
);

final class TrainingSender extends Notifier<TrainingPrize?> {
  bool _isSending = false;
  bool _hasMore = false;

  @override
  TrainingPrize? build() {
    ref.watch(accountProvider.select((account) => account?.id));
    if (ref.watch(isOnlineProvider) && ref.watch(isVisibleProvider)) {
      final soon = Timer(Duration.zero, () => unawaited(send()));
      ref.onDispose(soon.cancel);
    }
    return stateOrNull;
  }

  Future<void> send() async {
    if (_isSending) {
      _hasMore = true;
      return;
    }
    _isSending = true;
    try {
      do {
        _hasMore = false;
        await _sendAll();
      } while (_hasMore && ref.mounted);
    } finally {
      _isSending = false;
    }
  }

  Future<void> _sendAll() async {
    final player = ref.read(accountProvider)?.id;
    if (player == null || !ref.read(isOnlineProvider)) return;
    bool isGone() => !ref.mounted || ref.read(accountProvider)?.id != player;
    final training = ref.read(servicesProvider).training;
    final mine = training.mine();
    if (_waiting(mine.atHand?.value).isEmpty) return;
    final counted = await mine.load();
    if (isGone()) return;
    if (counted case Ok(:final value)) {
      for (final MapEntry(key: id, value: shots) in _waiting(value).entries) {
        final result = await training.save(id, [
          for (final shot in shots) shot.toMap(),
        ]);
        if (isGone()) return;
        switch (result) {
          case Ok(value: final coins) when coins > 0:
            state = (
              number: (state?.number ?? 0) + 1,
              stage: CarromLessons.byId(id)!.stage,
              coins: coins,
            );
          case Ok():
            break;
          case Err(failure: RuleFailure()):
            ref.read(trainingSolutionsProvider.notifier).drop(id);
          case Err():
            // The next time there is a connection.
            return;
        }
      }
    }
  }

  /// What the server has fewer stars for than this phone.
  Map<String, List<CarromShot>> _waiting(Training? counted) => {
    for (final MapEntry(:key, :value)
        in ref.read(trainingSolutionsProvider).entries)
      if (TrainingSolutions.starsOf(key, value) > (counted?.stars[key] ?? 0))
        key: value,
  };
}
