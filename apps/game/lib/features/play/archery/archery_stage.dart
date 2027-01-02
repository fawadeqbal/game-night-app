import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_game_render/gn_game_render.dart';

/// The range is behind the whole screen, and what happens on it is up to the
/// board in the middle. This is what the two share.
final class ArcheryStage {
  /// The moment that is drawn.
  final scene = ValueNotifier<ArcheryScene?>(null);

  /// Null while they are read.
  final pictures = ValueNotifier<ArcheryPictures?>(null);

  /// What is straight ahead, 0 to 1 from the top of the screen.
  final middle = ValueNotifier<double>(.46);

  /// How far the string is drawn, 0 to 1, for the bar that does it.
  final pull = ValueNotifier<double>(0);
  Size size = Size.zero;
  bool _isOpen = true;

  /// Gets the pictures for the distances of this game.
  Future<void> open({required bool isFar}) async {
    final all = await ArcheryPictures.load(isFar: isFar);
    if (_isOpen) pictures.value = all;
  }

  void _close() {
    _isOpen = false;
    scene.dispose();
    pictures.dispose();
    middle.dispose();
    pull.dispose();
  }
}

final archeryStageProvider = Provider.autoDispose<ArcheryStage>((ref) {
  final stage = ArcheryStage();
  ref.onDispose(() {
    stage._close();
    ArcheryPictures.letGo();
  });
  return stage;
});

/// The range, with a little shade where words stand on it.
class ArcheryBackdrop extends ConsumerWidget {
  const ArcheryBackdrop({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(archeryStageProvider);
    return LayoutBuilder(
      builder: (context, box) {
        stage.size = box.biggest;
        return Stack(
          fit: StackFit.expand,
          children: [
            ListenableBuilder(
              listenable: Listenable.merge([stage.pictures, stage.middle]),
              builder: (context, _) => ArcheryView(
                pictures: stage.pictures.value,
                scene: stage.scene,
                middle: stage.middle.value,
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: ArcheryColors.veils,
                  stops: [0, .1, .3],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
