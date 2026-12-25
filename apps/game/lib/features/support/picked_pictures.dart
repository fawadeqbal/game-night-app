import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// A picture for a message that isn't sent yet.
final class PickedPicture {
  PickedPicture(this.bytes);

  final Uint8List bytes;
  late final image = MemoryImage(bytes);

  /// Where it is stored, once it is.
  String? place;
}

/// Stores those of [pictures] that aren't yet, and says where all of them are.
/// Trying again goes on where it stopped.
Future<Result<List<String>>> storePictures(
  SupportRepository support,
  List<PickedPicture> pictures,
) async {
  for (final picture in pictures) {
    if (picture.place != null) continue;
    switch (await support.addPicture(picture.bytes)) {
      case Ok(:final value):
        picture.place = value;
      case Err(:final failure):
        return Err(failure);
    }
  }
  return Ok([for (final picture in pictures) picture.place!]);
}

/// For a form that can take pictures along.
mixin PicksPictures<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  List<PickedPicture> pictures = [];

  /// A guest's pictures would belong to nobody once the guest is gone.
  bool get canPick => !(ref.read(accountProvider)?.isGuest ?? true);

  Future<void> pickPicture() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    if (!canPick) return toasts.show(words.supportSaveForPictures);
    if (pictures.length >= SupportRules.mostPictures) {
      return toasts.show(words.supportMostPictures);
    }
    final Uint8List? picture;
    try {
      picture = await ref.read(servicesProvider).photos.pickWhole();
    } on FormatException {
      return toasts.show(words.photoUnreadable, ToastKind.error);
    }
    if (picture == null || !mounted) return;
    setState(() => pictures = [...pictures, PickedPicture(picture!)]);
  }

  void dropPicture(PickedPicture picture) {
    setState(
      () => pictures = [
        for (final other in pictures)
          if (other != picture) other,
      ],
    );
    if (picture.place case final place?) {
      unawaited(ref.read(servicesProvider).support.dropPicture(place));
    }
  }

  /// What was picked. A tap takes one out again.
  Widget pickedRow() {
    final words = AppLocalizations.of(context);
    return Wrap(
      spacing: Space.x8,
      runSpacing: Space.x8,
      children: [
        for (final picture in pictures)
          PictureThumb(
            key: ObjectKey(picture),
            image: picture.image,
            label: words.supportRemovePicture,
            isPicked: true,
            onPressed: () => dropPicture(picture),
          ),
      ],
    );
  }
}
