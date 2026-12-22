import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Shows the player's photo and what can be done about it. Guests save their
/// progress first: a photo needs someone it belongs to.
Future<void> changePhoto(BuildContext context, WidgetRef ref) async {
  if (ref.read(accountProvider)?.isGuest ?? true) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final isSaving = await showConfirmSheet(
      context,
      title: words.photoSaveFirst,
      body: words.gateBody,
      action: words.saveProgress,
      cancel: words.notNow,
    );
    if (isSaving) navigation.open(AppScreen.save.path);
    return;
  }
  await showGameSheet<void>(context, builder: (_) => const _PhotoSheet());
}

class _PhotoSheet extends ConsumerStatefulWidget {
  const _PhotoSheet();

  @override
  ConsumerState<_PhotoSheet> createState() => _PhotoSheetState();
}

class _PhotoSheetState extends ConsumerState<_PhotoSheet>
    with Submitting<_PhotoSheet> {
  static const double _size = 160;

  Future<void> _pick() async {
    final words = AppLocalizations.of(context);
    final services = ref.read(servicesProvider);
    final old = ref.read(profileProvider).value?.photo;
    final Uint8List? picture;
    try {
      picture = await services.photos.pick();
    } on FormatException {
      return showProblem(words.photoUnreadable);
    }
    if (picture == null || !mounted) return;
    await _save(
      () => services.profile.setPhoto(picture!, oldPhoto: old),
      words.photoSaved,
    );
  }

  Future<void> _remove(String photo) => _save(
    () => ref.read(servicesProvider).profile.removePhoto(photo),
    AppLocalizations.of(context).photoRemoved,
  );

  Future<void> _save(
    Future<Result<Object?>> Function() ask,
    String done,
  ) async {
    final me = ref.read(accountProvider)?.id ?? '';
    if (!await submit(ask) || !mounted) return;
    ref.read(photosProvider.notifier).forget(me);
    ref.read(toastsProvider.notifier).show(done, ToastKind.ok);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final photo = ref.watch(profileProvider).value?.photo;
    return GameSheet(
      title: words.photoTitle,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          Center(
            child: GameAvatar(
              name: ref.watch(accountProvider)?.name ?? '',
              color: GameAvatar.colors.first,
              size: _size,
              ring: ProfileHead.ring,
              image: ref.watch(myPhotoProvider),
            ),
          ),
          Lead(words.photoNote),
          if (problem case final problem?) Notice(problem),
          GameButton(
            label: photo == null ? words.photoAdd : words.photoChange,
            kind: GameButtonKind.gold,
            icon: const GameIcon(GameIcons.CAM),
            busyLabel: isBusy ? words.pleaseWait : null,
            onPressed: () => unawaited(_pick()),
          ),
          if (photo != null && !isBusy)
            ConfirmButton(
              label: words.photoRemove,
              confirmLabel: words.photoTapRemove,
              onConfirmed: () => unawaited(_remove(photo)),
            ),
        ],
      ),
    );
  }
}
