import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/silenced.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/room/room_line.dart';
import 'package:game_night/features/safety/report_sheet.dart';
import 'package:game_night/features/safety/safety_actions.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// What to do about a player who isn't nice: mute, block or report. In a
/// room, [roomCode] goes with the report.
Future<void> showSafetySheet(
  BuildContext context, {
  required String userId,
  required String name,
  String? roomCode,
}) => showGameSheet(
  context,
  builder: (_) => _SafetySheet(context, userId, name, roomCode),
);

class _SafetySheet extends ConsumerWidget {
  const _SafetySheet(this.page, this.userId, this.name, this.roomCode);

  /// Where the next sheet opens from.
  final BuildContext page;
  final String userId;
  final String name;
  final String? roomCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final isMuted = ref.watch(mutedProvider).containsKey(userId);
    final isBlocked = ref.watch(isBlockedProvider(userId));
    final canBlock = ref.watch(blockedProvider).value != null;
    final isGuest = ref.watch(accountProvider)?.isGuest ?? true;
    // The server doesn't know who sits around a phone's own hotspot.
    final isNearby = switch (roomCode) {
      final code? => ref.watch(roomLineProvider(code)).isNearby,
      null => false,
    };
    void close() => Navigator.of(context).pop();
    SafetyActions actions() =>
        SafetyActions(context, ref, userId: userId, name: name);
    return GameSheet(
      title: name,
      onClose: close,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x10,
        children: [
          if (!isBlocked) ...[
            SmallNote(words.muteNote),
            GameButton(
              label: isMuted ? words.unmuteThem(name) : words.muteThem(name),
              kind: GameButtonKind.soft,
              onPressed: () {
                actions().mute(isOn: !isMuted);
                close();
              },
            ),
          ],
          if (canBlock && !isNearby) ...[
            SmallNote(words.blockNote),
            if (isBlocked)
              GameButton(
                label: words.unblockThem(name),
                kind: GameButtonKind.soft,
                onPressed: () {
                  unawaited(actions().block(isOn: false));
                  close();
                },
              )
            else
              ConfirmButton(
                label: words.blockThem(name),
                confirmLabel: words.blockSure(name),
                onConfirmed: () {
                  unawaited(actions().block(isOn: true));
                  close();
                },
              ),
          ],
          if (!isGuest && !isNearby)
            GameButton(
              label: words.reportThem(name),
              kind: GameButtonKind.soft,
              icon: const GameIcon(GameIcons.scoreInfo),
              onPressed: () {
                close();
                if (!page.mounted) return;
                unawaited(
                  showReportSheet(
                    page,
                    userId: userId,
                    name: name,
                    roomCode: roomCode,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
