import 'package:flutter/widgets.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Whether a room or tournament is public. Only its host can change that, with
/// [onChanged].
class WhoCanJoin extends StatelessWidget {
  const WhoCanJoin({
    required this.isPublic,
    this.onChanged,
    this.note,
    super.key,
  });

  final bool isPublic;
  final ValueChanged<bool>? onChanged;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return LabeledField(
      label: words.whoCanJoin,
      isLarge: true,
      gap: Space.x6,
      note: note,
      child: switch (onChanged) {
        final onChanged? => SplitChoice(
          options: {
            true: (GameIcons.resultGlobe, words.publicRoom),
            false: (GameIcons.lock, words.inviteOnly),
          },
          value: isPublic,
          onChanged: onChanged,
        ),
        null => IconNote(
          icon: GameIcon(isPublic ? GameIcons.resultGlobe : GameIcons.lock),
          text: isPublic ? words.publicRoom : words.inviteOnly,
        ),
      },
    );
  }
}
