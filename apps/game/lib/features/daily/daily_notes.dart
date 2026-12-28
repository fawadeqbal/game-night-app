import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// What this phone knows of the day's tries and the server may not.
@immutable
final class DailyNotes {
  const DailyNotes({
    required this.day,
    this.finished = const {},
    this.open = const [],
  });

  factory DailyNotes.fromJson(Map<String, Object?> json) => DailyNotes(
    day: json['day']! as String,
    finished: {
      for (final MapEntry(:key, :value) in (json['done']! as Map).entries)
        int.parse(key as String): _shots(value),
    },
    open: _shots(json['open']),
  );

  static const none = DailyNotes(day: '');

  final String day;

  /// The shots of each try that is over, by its number from 1.
  final Map<int, List<CarromShot>> finished;

  /// The shots so far of the try that is being played.
  final List<CarromShot> open;

  static List<CarromShot> _shots(Object? value) => [
    for (final shot in value! as List) CarromShot.fromMap((shot as Map).cast()),
  ];

  static List<Object?> _maps(List<CarromShot> shots) => [
    for (final shot in shots) shot.toMap(),
  ];

  Map<String, Object?> toJson() => {
    'day': day,
    'done': {
      for (final MapEntry(:key, :value) in finished.entries)
        '$key': _maps(value),
    },
    'open': _maps(open),
  };
}

/// They stay when the app closes or the connection is gone, so a try is never
/// lost, and never had twice.
final dailyNotesProvider = NotifierProvider<DailyNotebook, DailyNotes>(
  DailyNotebook.new,
);

final class DailyNotebook extends Notifier<DailyNotes> {
  /// One for each player, because choices stay when a player signs out.
  static String settingOf(String player) => 'daily_shot_$player';

  @override
  DailyNotes build() {
    final player = ref.watch(accountProvider.select((account) => account?.id));
    if (player == null) return DailyNotes.none;
    final saved = ref.watch(
      settingsProvider.select((all) => all[settingOf(player)]),
    );
    if (saved == null) return DailyNotes.none;
    try {
      return DailyNotes.fromJson((jsonDecode(saved) as Map).cast());
    } on Object {
      // From another version of the app.
      return DailyNotes.none;
    }
  }

  /// The try of [day] that is being played has these [shots] so far.
  void play(String day, List<CarromShot> shots) =>
      _write(DailyNotes(day: day, finished: _finishedOf(day), open: shots));

  /// Try [number] of [day] is over, solved or not.
  void finish(String day, int number, List<CarromShot> shots) => _write(
    DailyNotes(day: day, finished: {..._finishedOf(day), number: shots}),
  );

  /// The server has heard of try [number], or doesn't take it.
  void drop(String day, int number) {
    if (state.day != day) return;
    _write(
      DailyNotes(
        day: day,
        finished: {...state.finished}..remove(number),
        open: state.open,
      ),
    );
  }

  Map<int, List<CarromShot>> _finishedOf(String day) =>
      state.day == day ? state.finished : const {};

  void _write(DailyNotes notes) {
    final player = ref.read(accountProvider)?.id;
    if (player == null) return;
    ref
        .read(settingsProvider.notifier)
        .set(settingOf(player), jsonEncode(notes.toJson()));
  }
}
