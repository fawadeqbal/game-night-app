import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/ranked/season_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// How long a season still runs, kept up to date.
class SeasonLeft extends ConsumerStatefulWidget {
  const SeasonLeft(this.season, {super.key});

  final SeasonMonth season;

  @override
  ConsumerState<SeasonLeft> createState() => _SeasonLeftState();
}

class _SeasonLeftState extends ConsumerState<SeasonLeft> {
  static const _every = Duration(seconds: 30);

  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_every, (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(servicesProvider).clock.now();
    return SoftPill(
      AppLocalizations.of(context)
          .seasonLeft(widget.season.end.difference(now)),
    );
  }
}
