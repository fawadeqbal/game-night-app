import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:game_night/features/locker/look_buttons.dart';
import 'package:game_night/features/locker/look_picture.dart';
import 'package:game_night/features/locker/try_sheet.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// How many tiles fit next to each other.
int lockerColumns(BuildContext context) => isLargeText(context) ? 1 : 2;

/// Looks to try on, and to buy or use.
class LookGrid extends StatelessWidget {
  const LookGrid(this.looks, {super.key});

  final List<LockerLook> looks;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return TileGrid(
      columns: lockerColumns(context),
      isLong: true,
      children: [
        for (final item in looks)
          LookTile(
            key: ValueKey(item.look),
            picture: LookPicture(item.kind, item.id),
            name: words.lookName(item.kind, item.id),
            note: lookNote(words, item),
            isInUse: item.isInUse,
            tryLabel: words.lookTry(words.lookName(item.kind, item.id)),
            onTry: () => unawaited(showTrySheet(context, item.kind, item.id)),
            actions: [LookButtons(item)],
          ),
      ],
    );
  }
}
