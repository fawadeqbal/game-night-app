import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/looks/look_art.dart';

/// Draws a small picture full of soft shadows once, and shows the same image
/// wherever it is needed again. Phones draw a page anew for every frame it
/// moves, and a die alone has a dozen blurs.
///
/// For pictures many places share. A big one of its own is a `BakedPaint`.
class KeptPaint extends StatelessWidget {
  const KeptPaint({
    required this.id,
    required this.painter,
    this.size = Size.zero,
    this.reach = 0,
    this.art,
    this.child,
    super.key,
  });

  /// Only its painter, for a widget that has a [CustomPaint] already. Where
  /// shadows cost nothing it is [painter] itself.
  static CustomPainter painterOf(
    BuildContext context, {
    required Object id,
    required CustomPainter painter,
    required double reach,
  }) => KeptPictures.instance.isSlow
      ? _KeptPainter(
          id,
          painter,
          reach: reach,
          sharpness: MediaQuery.devicePixelRatioOf(context),
        )
      : painter;

  /// Everything the picture depends on, such as a record of a kind and its
  /// colours. Two with the same id and size are the same picture.
  final Object id;
  final CustomPainter painter;
  final Size size;

  /// How far it draws outside of its box.
  final double reach;

  /// What the picture is drawn from. It is drawn again once that is read.
  final LookArt? art;

  /// On top of it. The picture is as big as this.
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: size,
    painter: _KeptPainter(
      id,
      painter,
      reach: reach,
      art: art,
      sharpness: MediaQuery.devicePixelRatioOf(context),
    ),
    child: child,
  );
}

class _KeptPainter extends CustomPainter {
  _KeptPainter(
    this.id,
    this.painter, {
    required this.reach,
    required this.sharpness,
    this.art,
  }) : super(repaint: Listenable.merge([art, KeptPictures.instance]));

  final Object id;
  final CustomPainter painter;
  final double reach;
  final LookArt? art;

  /// Pixels to the point.
  final double sharpness;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final key = (id, size, reach, sharpness, art?.isLoaded);
    final image = KeptPictures.instance.of(key, () => _draw(size));
    if (image == null) return painter.paint(canvas, size);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset(-reach, -reach) &
          Size(image.width.toDouble(), image.height.toDouble()) / sharpness,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  ui.Image _draw(Size size) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(sharpness)
      ..translate(reach, reach);
    painter.paint(canvas, size);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      ((size.width + 2 * reach) * sharpness).ceil(),
      ((size.height + 2 * reach) * sharpness).ceil(),
    );
    picture.dispose();
    return image;
  }

  @override
  bool shouldRepaint(_KeptPainter old) =>
      old.id != id || old.reach != reach || old.sharpness != sharpness;
}

/// The pictures of every [KeptPaint].
///
/// To make one, most phones and browsers need no time. The engine that Safari
/// and Firefox get reads each back from the graphics chip and stands still
/// meanwhile, so a page full of them would open late. There they are made one
/// by one once the page is open, and until then each is drawn as it is.
final class KeptPictures extends ChangeNotifier {
  @visibleForTesting
  KeptPictures({required this.isSlow});

  static final instance = KeptPictures(
    isSlow: kIsWeb && !const bool.fromEnvironment('dart.tool.dart2wasm'),
  );

  final bool isSlow;

  /// About two lockers full.
  static const _most = 96;

  /// Longer than a page takes to open.
  static const _wait = Duration(milliseconds: 600);
  static const _pause = Duration(milliseconds: 40);

  final _kept = <Object, ui.Image>{};
  final _wanted = <Object, ui.Image Function()>{};
  Timer? _next;

  /// The picture called [key], or null when it comes later.
  ui.Image? of(Object key, ui.Image Function() draw) {
    // Taken out and put back: the one that wasn't used for longest is first.
    final image = _kept.remove(key);
    if (image != null) return _kept[key] = image;
    if (!isSlow) return _keep(key, draw());
    _wanted[key] = draw;
    _next?.cancel();
    _next = Timer(_wait, _make);
    return null;
  }

  ui.Image _keep(Object key, ui.Image image) {
    _kept[key] = image;
    if (_kept.length > _most) _kept.remove(_kept.keys.first)!.dispose();
    return image;
  }

  void _make() {
    final key = _wanted.keys.first;
    _keep(key, _wanted.remove(key)!());
    if (_wanted.isNotEmpty) {
      _next = Timer(_pause, _make);
    } else {
      _next = null;
      notifyListeners();
    }
  }
}
