import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// How the app draws. [auto] goes by what the phone can keep up with.
enum GraphicsChoice { auto, smooth, full }

final graphicsChoiceProvider =
    NotifierProvider<GraphicsChoiceNotifier, GraphicsChoice>(
      GraphicsChoiceNotifier.new,
    );

final class GraphicsChoiceNotifier extends Notifier<GraphicsChoice> {
  static const _setting = 'graphics';

  @override
  GraphicsChoice build() {
    final saved = ref.watch(settingsProvider.select((all) => all[_setting]));
    return GraphicsChoice.values.asNameMap()[saved] ?? GraphicsChoice.auto;
  }

  /// Choosing again also forgets that this phone was slow.
  void choose(GraphicsChoice choice) {
    ref.read(settingsProvider.notifier)
      ..set(_setting, choice == GraphicsChoice.auto ? null : choice.name)
      ..set(_slow, null);
  }
}

/// The setting that remembers that this phone couldn't keep up.
const _slow = 'graphics_slow';

/// Whether to leave out what a slow phone can do without.
final isLightProvider = Provider<bool>(
  (ref) => switch (ref.watch(graphicsChoiceProvider)) {
    GraphicsChoice.smooth => true,
    GraphicsChoice.full => false,
    GraphicsChoice.auto =>
      ref.watch(servicesProvider).isSmallPhone ||
          ref.watch(settingsProvider.select((all) => all[_slow])) != null,
  },
);

/// Tells from how long pictures take whether a phone keeps up.
final class FrameJudge {
  /// Those in which a page opens for the first time say nothing.
  static const _warmUp = 60;

  /// Judged together.
  static const _batch = 240;

  /// More late ones than this in a batch can be seen as stutter.
  static const _most = _batch ~/ 10;

  /// Two in a row, so one busy moment doesn't count.
  static const _batches = 2;

  static const _onTime = Duration(microseconds: 16667);

  int _seen = -_warmUp;
  int _late = 0;
  int _slowBatches = 0;

  /// Takes one picture into account. True once it is clear that the phone is
  /// too slow.
  bool add({required Duration build, required Duration raster}) {
    _seen++;
    if (_seen <= 0) return false;
    // They are made one after the other, on two threads.
    if (build > _onTime || raster > _onTime) _late++;
    if (_seen < _batch) return false;
    _slowBatches = _late > _most ? _slowBatches + 1 : 0;
    _seen = 0;
    _late = 0;
    return _slowBatches >= _batches;
  }
}

/// Gives everything in the app the quality it draws with, and lowers it when
/// the phone turns out not to keep up.
class GraphicsHost extends ConsumerStatefulWidget {
  const GraphicsHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<GraphicsHost> createState() => _GraphicsHostState();
}

class _GraphicsHostState extends ConsumerState<GraphicsHost> {
  var _judge = FrameJudge();
  bool _isWatching = false;

  void _watch({required bool on}) {
    if (on == _isWatching) return;
    _isWatching = on;
    if (on) {
      _judge = FrameJudge();
      SchedulerBinding.instance.addTimingsCallback(_onFrames);
    } else {
      SchedulerBinding.instance.removeTimingsCallback(_onFrames);
    }
  }

  void _onFrames(List<FrameTiming> frames) {
    for (final frame in frames) {
      if (!_judge.add(
        build: frame.buildDuration,
        raster: frame.rasterDuration,
      )) {
        continue;
      }
      _watch(on: false);
      ref.read(settingsProvider.notifier).set(_slow, 'yes');
      return;
    }
  }

  @override
  void dispose() {
    _watch(on: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLight = ref.watch(isLightProvider);
    _watch(
      on: !isLight && ref.watch(graphicsChoiceProvider) == GraphicsChoice.auto,
    );
    return Graphics(isLight: isLight, child: widget.child);
  }
}
