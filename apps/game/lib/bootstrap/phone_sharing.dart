import 'package:flutter/services.dart';
import 'package:game_night/app/sharing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

final class PhoneSharing implements Sharing {
  const PhoneSharing();

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<void> share(
    String text, {
    String? title,
    Uint8List? picture,
    Rect? from,
  }) => SharePlus.instance.share(
    ShareParams(
      text: text,
      subject: title,
      files: picture == null
          ? null
          : [XFile.fromData(picture, mimeType: 'image/png')],
      fileNameOverrides: picture == null ? null : const ['game-night.png'],
      sharePositionOrigin: from,
    ),
  );

  /// This address opens the app where it is installed, and its page elsewhere.
  @override
  Future<bool> whatsApp(String text) async {
    try {
      return await launchUrl(
        Uri.https('wa.me', '/', {'text': text}),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      return false;
    }
  }
}
