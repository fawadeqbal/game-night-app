import 'dart:async';
import 'dart:math' as math;

import 'package:gn_design_system/src/board/page_backdrop.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:material_ui/material_ui.dart';

/// How one page follows another, on Android and in browsers. The page that
/// leaves is gone before the next one shows, so their words never lie over
/// each other. Both go the same short way, forward or back, over a felt that
/// stays.
class PageMotion extends PageTransitionsBuilder {
  const PageMotion();

  @override
  Duration get transitionDuration => Motion.open;

  @override
  Duration get reverseTransitionDuration => Motion.close;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => MediaQuery.disableAnimationsOf(context)
      ? child
      : _MovingPage(
          coming: animation,
          covered: secondaryAnimation,
          child: child,
        );
}

class _MovingPage extends StatefulWidget {
  const _MovingPage({
    required this.coming,
    required this.covered,
    required this.child,
  });

  /// From 0 to 1 when the page opens, and back when it closes.
  final Animation<double> coming;

  /// The same for the page that opens on top of it.
  final Animation<double> covered;
  final Widget child;

  @override
  State<_MovingPage> createState() => _MovingPageState();
}

class _MovingPageState extends State<_MovingPage>
    with SingleTickerProviderStateMixin {
  /// As a part of the page's width.
  static const double _way = .08;

  static const _fadeOut = Interval(0, .35);
  static const _fadeIn = Interval(.25, .75, curve: Curves.easeOut);
  static const _slide = Curves.easeOutCubic;

  /// A page that leaves is one picture until it is gone, so however much is
  /// on it, the phone is free for the page that comes.
  final _picture = SnapshotController();

  /// Uncovers the page when all the ones on top went in one step, such as
  /// from a game back home. The navigator moves only the topmost then.
  late final _uncover = AnimationController(vsync: this, value: 1);
  final _covered = ProxyAnimation();
  bool _wasCovered = false;

  late CurvedAnimation _fadeComing;
  late CurvedAnimation _slideComing;
  late CurvedAnimation _fadeCovered;
  late CurvedAnimation _slideCovered;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(_MovingPage old) {
    super.didUpdateWidget(old);
    if (old.coming == widget.coming && old.covered == widget.covered) return;
    _stop(old);
    _start();
  }

  @override
  void dispose() {
    _stop(widget);
    _covered.parent = null;
    _uncover.dispose();
    _picture.dispose();
    super.dispose();
  }

  // Going back is the same motion the other way round, not the same one played
  // backwards: that would wait first and then jump.
  void _start() {
    final _MovingPage(:coming, :covered) = widget;
    _covered.parent = covered;
    _fadeComing = CurvedAnimation(
      parent: coming,
      curve: _fadeIn,
      reverseCurve: _fadeOut.flipped,
    );
    _slideComing = CurvedAnimation(
      parent: coming,
      curve: _slide,
      reverseCurve: _slide.flipped,
    );
    _fadeCovered = CurvedAnimation(
      parent: _covered,
      curve: _fadeOut,
      reverseCurve: _fadeIn.flipped,
    );
    _slideCovered = CurvedAnimation(
      parent: _covered,
      curve: _slide,
      reverseCurve: _slide.flipped,
    );
    coming.addStatusListener(_changed);
    covered.addStatusListener(_changed);
    _look();
  }

  void _stop(_MovingPage page) {
    page.coming.removeStatusListener(_changed);
    page.covered.removeStatusListener(_changed);
    _fadeComing.dispose();
    _slideComing.dispose();
    _fadeCovered.dispose();
    _slideCovered.dispose();
  }

  void _look() {
    final covered = widget.covered;
    if (_wasCovered && covered.isDismissed) {
      _uncover.value = 1;
      _covered.parent = _uncover;
      unawaited(
        _uncover
            .animateBackWith(
              SteadyMotion(from: 1, isForward: false, length: Motion.close),
            )
            .then((_) => setState(() => _covered.parent = widget.covered)),
      );
    } else if (!covered.isDismissed) {
      _uncover.stop();
      _covered.parent = covered;
    }
    _wasCovered = covered.isCompleted;
    _picture.allowSnapshotting =
        covered.status == AnimationStatus.forward ||
        widget.coming.status == AnimationStatus.reverse;
  }

  void _changed(AnimationStatus status) => setState(_look);

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    Widget moving(
      Animation<double> fade,
      Animation<double> slide,
      double from,
      double to,
      Widget child,
    ) => FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide.drive(
          Tween(begin: Offset(from, 0), end: Offset(to, 0)),
        ),
        textDirection: direction,
        child: child,
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        // Under both pages, where there would be nothing.
        if (_covered.isAnimating) const PageBackdrop(),
        KeyedSubtree(
          key: const ValueKey('page'),
          child: moving(
            _fadeComing,
            _slideComing,
            _way,
            0,
            moving(
              ReverseAnimation(_fadeCovered),
              _slideCovered,
              0,
              -_way,
              SnapshotWidget(
                controller: _picture,
                mode: SnapshotMode.permissive,
                autoresize: true,
                child: widget.child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A page of the app's router. It moves as the theme says, but never skips a
/// part of the way: building a full page takes longer than one picture, and
/// by the clock the start of the motion would be over before it is seen.
class SteadyPage extends Page<void> {
  const SteadyPage({
    required this.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => _SteadyRoute(this);
}

class _SteadyRoute extends PageRoute<void>
    with MaterialRouteTransitionMixin<void> {
  _SteadyRoute(SteadyPage page) : super(settings: page);

  @override
  Widget buildContent(BuildContext context) => (settings as SteadyPage).child;

  @override
  bool get maintainState => true;

  @override
  Simulation? createSimulation({required bool forward}) {
    if (MediaQuery.disableAnimationsOf(navigator!.context)) return null;
    return SteadyMotion(
      from: controller!.value,
      isForward: forward,
      length: forward ? transitionDuration : reverseTransitionDuration,
    );
  }
}

/// Goes evenly to 1, or to 0 when not [isForward]. However late a picture is,
/// it goes on by [_longest] at most.
class SteadyMotion extends Simulation {
  SteadyMotion({
    required double from,
    required this.isForward,
    required Duration length,
  }) : _at = from,
       _perSecond =
           Duration.microsecondsPerSecond / math.max(length.inMicroseconds, 1);

  final bool isForward;
  final double _perSecond;
  double _at;
  double _seen = 0;

  /// Two pictures at 60 a second.
  static const double _longest = 1 / 30;

  @override
  double x(double time) {
    final step = (time - _seen).clamp(0, _longest) * _perSecond;
    _seen = math.max(time, _seen);
    return _at = (isForward ? _at + step : _at - step).clamp(0, 1);
  }

  @override
  double dx(double time) => isForward ? _perSecond : -_perSecond;

  @override
  bool isDone(double time) => isForward ? _at >= 1 : _at <= 0;
}
