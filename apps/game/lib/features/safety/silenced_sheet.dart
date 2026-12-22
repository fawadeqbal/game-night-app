import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/silenced.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/safety/safety_actions.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Everyone muted or blocked, with the way back.
Future<void> showSilencedSheet(BuildContext context) =>
    showGameSheet(context, builder: (_) => const _SilencedSheet());

class _SilencedSheet extends ConsumerWidget {
  const _SilencedSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final blocked = {
      for (final person in ref.watch(blockedProvider).value ?? const <Person>[])
        person.userId: person.name,
    };
    final muted = {
      for (final MapEntry(key: id, value: name)
          in ref.watch(mutedProvider).entries)
        if (!blocked.containsKey(id)) id: name,
    };
    PlayerRow row(String userId, String name, {required bool isBlocked}) {
      final actions = SafetyActions(context, ref, userId: userId, name: name);
      return PlayerRow(
        key: ValueKey(userId),
        avatar: PlayerAvatar(userId: userId, name: name),
        name: name,
        detail: isBlocked ? words.blocked : words.muted,
        trailing: RowButton(
          label: isBlocked ? words.unblock : words.unmute,
          spokenLabel: isBlocked
              ? words.unblockThem(name)
              : words.unmuteThem(name),
          onPressed: isBlocked
              ? () => unawaited(actions.block(isOn: false))
              : () => actions.mute(isOn: false),
        ),
      );
    }

    return GameSheet(
      title: words.safetyList,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          if (blocked.isEmpty && muted.isEmpty) Lead(words.safetyNone),
          for (final MapEntry(key: id, value: name) in blocked.entries)
            row(id, name, isBlocked: true),
          for (final MapEntry(key: id, value: name) in muted.entries)
            row(id, name, isBlocked: false),
        ],
      ),
    );
  }
}
