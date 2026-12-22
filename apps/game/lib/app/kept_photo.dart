import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';

/// Pictures from the internet that stay on this phone.
// ignore: one_member_abstracts, a phone has one and a test has another
abstract interface class PictureFiles {
  /// From this phone, or else from [address]. Throws when it can't.
  Future<Uint8List> load(Uri address);
}

/// A player's photo by where it is stored. A new photo is stored in another
/// place, so one that is on the phone never gets old.
ImageProvider keptPhoto(Ref ref, String photo) {
  final services = ref.watch(servicesProvider);
  return KeptPhoto(services.profile.photoUrl(photo), services.pictures);
}

@immutable
final class KeptPhoto extends ImageProvider<KeptPhoto> {
  const KeptPhoto(this.address, this._files);

  final Uri address;
  final PictureFiles _files;

  @override
  Future<KeptPhoto> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(KeptPhoto key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(
        codec: _load(key, decode),
        scale: 1,
        debugLabel: '$address',
      );

  Future<ui.Codec> _load(KeptPhoto key, ImageDecoderCallback decode) async {
    try {
      final bytes = await _files.load(address);
      return await decode(await ui.ImmutableBuffer.fromUint8List(bytes));
    } on Object {
      // So that the next time it is on a screen it tries again.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is KeptPhoto && other.address == address;
  @override
  int get hashCode => address.hashCode;
}
