import 'package:flutter/widgets.dart';
import 'package:game_night/features/training/lesson_screen.dart';
import 'package:game_night/features/training/training_screen.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The training, or the challenge that the address names.
class TrainingGate extends StatelessWidget {
  const TrainingGate(this.lesson, {super.key});

  final String? lesson;

  @override
  Widget build(BuildContext context) {
    final id = lesson;
    return id == null || CarromLessons.byId(id) == null
        ? const TrainingScreen()
        : LessonScreen(id, key: ValueKey(id));
  }
}
