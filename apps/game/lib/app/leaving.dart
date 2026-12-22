import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// What to ask before leaving or deleting something, and to say after it.
typedef LeaveWords = ({String title, String body, String action, String done});

/// In [instantProvider] while the room or tournament with [id] is being left,
/// so lists leave it out before the server has answered.
Object leavingKey(String id) => (id, 'leaving');

/// Asks first, then leaves or deletes what has [id]. [refresh] reads the list
/// it was in again.
Future<void> askToLeave(
  BuildContext context,
  WidgetRef ref, {
  required String id,
  required LeaveWords words,
  required Future<Result<void>> Function() leave,
  required Future<void> Function() refresh,
}) async {
  final toasts = ref.read(toastsProvider.notifier);
  final instant = ref.read(instantProvider.notifier);
  final isSure = await showConfirmSheet(
    context,
    title: words.title,
    body: words.body,
    action: words.action,
    cancel: AppLocalizations.of(context).cancel,
  );
  if (!isSure) return;
  final hasLeft = await instant.change(leavingKey(id), true, () async {
    final result = await leave();
    if (result.isOk) await refresh();
    return result;
  });
  if (hasLeft) toasts.show(words.done);
}

/// The swipe that shares an invite.
SwipeAction inviteSwipe(
  BuildContext context,
  WidgetRef ref, {
  required String text,
  required String title,
}) => SwipeAction(
  label: AppLocalizations.of(context).inviteVerb,
  icon: GameIcons.swipeShare,
  tone: SwipeTone.blue,
  onSelected: () => ref
      .read(servicesProvider)
      .sharing
      .share(text, title: title, from: placeOf(context)),
);
