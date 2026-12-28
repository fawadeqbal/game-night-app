import 'package:game_night/features/play/carrom/carrom_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

extension TrainingWords on AppLocalizations {
  /// What a stage is called, and what it teaches.
  (String name, String about) stageOf(int stage) => switch (stage) {
    1 => (trnBeginner, trnBeginnerAbout),
    2 => (trnIntermediate, trnIntermediateAbout),
    _ => (trnAdvanced, trnAdvancedAbout),
  };

  String nameOf(CarromLesson lesson) => _of(lesson).$1;

  /// How to do it.
  String hintOf(CarromLesson lesson) => _of(lesson).$2;

  (String, String) _of(CarromLesson lesson) =>
      switch ((lesson.stage, lesson.place)) {
        (1, 1) => (trnName11, trnHint11),
        (1, 2) => (trnName12, trnHint12),
        (1, 3) => (trnName13, trnHint13),
        (1, 4) => (trnName14, trnHint14),
        (1, 5) => (trnName15, trnHint15),
        (1, 6) => (trnName16, trnHint16),
        (1, 7) => (trnName17, trnHint17),
        (1, 8) => (trnName18, trnHint18),
        (1, 9) => (trnName19, trnHint19),
        (1, 10) => (trnName110, trnHint110),
        _ => throw ArgumentError.value(lesson.id, 'lesson', 'has no words'),
      };

  /// What came of a shot.
  CarromStory lessonStoryOf(CarromEvent event) {
    final verdict = event.verdict;
    return switch (verdict.foul) {
      CarromFoul.striker => (text: trnStrikerIn, tone: StatusTone.bad),
      _? => (text: trnBackHit, tone: StatusTone.bad),
      null when verdict.returned.isNotEmpty => (
        text: trnBlackIn,
        tone: StatusTone.bad,
      ),
      null when verdict.shootsAgain => (text: trnIn, tone: StatusTone.good),
      null => (text: trnMissed, tone: StatusTone.plain),
    };
  }
}
