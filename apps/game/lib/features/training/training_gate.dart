import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/training/lesson_screen.dart';
import 'package:game_night/features/training/training_progress.dart';
import 'package:game_night/features/training/training_screen.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The training, or the challenge that the address names when its stage is
/// open.
class TrainingGate extends ConsumerWidget {
  const TrainingGate(this.lesson, {super.key});

  final String? lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = switch (this.lesson) {
      null => null,
      final id => CarromLessons.byId(id),
    };
    if (lesson == null) return const TrainingScreen();
    final isOpen = ref.watch(
      trainingProvider.select((training) => training.isOpen(lesson.stage)),
    );
    return isOpen
        ? LessonScreen(lesson.id, key: ValueKey(lesson.id))
        : const TrainingScreen();
  }
}
