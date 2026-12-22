import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/silenced.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Keeping one player away, and letting them back.
final class SafetyActions {
  SafetyActions(
    BuildContext context,
    WidgetRef ref, {
    required this.userId,
    required this.name,
  }) : _words = AppLocalizations.of(context),
       _toasts = ref.read(toastsProvider.notifier),
       _muted = ref.read(mutedProvider.notifier),
       _friends = ref.read(servicesProvider).friends;

  final String userId;
  final String name;
  final AppLocalizations _words;
  final Toasts _toasts;
  final MutedNotifier _muted;
  final FriendsRepository _friends;

  /// Only on this phone, so it works without a connection.
  void mute({required bool isOn}) {
    if (isOn) {
      _muted.mute(userId, name);
    } else {
      _muted.unmute(userId);
    }
    _toasts.show(isOn ? _words.nowMuted(name) : _words.nowUnmuted(name));
  }

  Future<void> block({required bool isOn}) async {
    final result = await _friends.block(userId, isOn: isOn);
    if (result case Err(:final failure)) return _toasts.showFailure(failure);
    _toasts.show(
      isOn ? _words.nowBlocked(name) : _words.nowUnblocked(name),
      ToastKind.ok,
    );
  }
}
