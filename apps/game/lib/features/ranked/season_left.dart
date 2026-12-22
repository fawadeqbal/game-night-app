import 'package:flutter/widgets.dart';
import 'package:game_night/app/time_left.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// How long a season still runs.
class SeasonLeft extends StatelessWidget {
  const SeasonLeft(this.season, {super.key});

  final SeasonMonth season;

  @override
  Widget build(BuildContext context) => TimeLeft(
    season.end,
    builder: (context, left) =>
        SoftPill(AppLocalizations.of(context).seasonLeft(left)),
  );
}
