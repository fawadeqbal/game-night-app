import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// When a tournament begins. Only its organiser sets it, with [onChanged]:
/// null takes the time away.
class CupStartTime extends ConsumerWidget {
  const CupStartTime({required this.at, required this.onChanged, super.key});

  final DateTime? at;
  final ValueChanged<DateTime?>? onChanged;

  /// How far ahead one can be planned.
  static const _ahead = Duration(days: 365);

  Future<void> _pick(BuildContext context, DateTime now) async {
    final set = at?.toLocal();
    final start = set == null || set.isBefore(now)
        ? now.add(const Duration(hours: 1))
        : set;
    final day = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: now,
      lastDate: now.add(_ahead),
    );
    if (day == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (time == null) return;
    onChanged?.call(
      DateTime(day.year, day.month, day.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final when = switch (at) {
      null => null,
      final at => words.weekdayAndTime(at),
    };
    final onChanged = this.onChanged;
    if (onChanged == null) {
      return when == null
          ? const SizedBox.shrink()
          : IconNote(
              icon: const GameIcon(GameIcons.clock),
              text: words.cupStarts(when),
            );
    }
    final clock = ref.watch(servicesProvider).clock;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x6,
      children: [
        ChosenRow.setting(
          picture: const GameIcon(GameIcons.clock),
          title: words.cupStartTime,
          detail: when ?? words.cupNoStartTime,
          actionLabel: when == null ? words.cupSetTime : words.change,
          onAction: () => unawaited(_pick(context, clock.now().toLocal())),
        ),
        SmallNote(words.cupStartNote),
        if (when != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: LinkButton(
              words.cupClearTime,
              onPressed: () => onChanged(null),
            ),
          ),
      ],
    );
  }
}
