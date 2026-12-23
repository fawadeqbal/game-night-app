import 'dart:async';
import 'dart:math' as math;

import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:material_ui/material_ui.dart';

/// How one page follows another, on Android and in browsers. The new page is
/// there from the first picture on: its felt and its bar stand still, so the
/// top of the screen never blinks, and only what is in a [PageArrival] glides
/// in. A page that comes back is there at once as it was, and glides a little.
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
  /// Uncovers the page when all the ones on top went in one step, such as
  /// from a game back home. The navigator moves only the topmost then.
  late final _uncover = AnimationController(vsync: this);
  final _covered = ProxyAnimation(kAlwaysDismissedAnimation);
  bool _wasCovered = false;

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
    super.dispose();
  }

  void _start() {
    widget.coming.addStatusListener(_changed);
    widget.covered.addStatusListener(_changed);
    _covered.parent = widget.covered;
    _look();
  }

  void _stop(_MovingPage page) {
    page.coming.removeStatusListener(_changed);
    page.covered.removeStatusListener(_changed);
  }

  void _look() {
    final covered = widget.covered;
    if (_wasCovered && covered.isDismissed) {
      _uncover.value = 1;
      _covered.parent = _uncover;
      unawaited(
        _uncover.animateBackWith(
          SteadyMotion(from: 1, isForward: false, length: Motion.close),
        ),
      );
    } else if (!covered.isDismissed) {
      _uncover.stop();
      _covered.parent = covered;
    }
    _wasCovered = covered.isCompleted;
  }

  void _changed(AnimationStatus status) => setState(_look);

  /// The page that goes is gone at once. The one under a new page needs
  /// nothing: the new one lies over all of it.
  bool get _isGone => widget.coming.status == AnimationStatus.reverse;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: _isGone ? 0 : 1,
    child: _Motions(
      coming: widget.coming,
      covered: _covered,
      child: widget.child,
    ),
  );
}

class _Motions extends InheritedWidget {
  const _Motions({
    required this.coming,
    required this.covered,
    required super.child,
  });

  final Animation<double> coming;
  final Animation<double> covered;

  @override
  bool updateShouldNotify(_Motions old) =>
      old.coming != coming || old.covered != covered;
}

/// The part of a page that glides in when the page opens. What is around it,
/// such as the bar at the top, stands still.
class PageArrival extends StatelessWidget {
  const PageArrival({required this.child, super.key});

  final Widget child;

  /// As a part of the page's width.
  static const double _way = .06;

  static final _fade = Tween<double>(
    begin: .3,
    end: 1,
  ).chain(CurveTween(curve: const Interval(0, .5)));
  static final _comes = Tween(
    begin: const Offset(_way, 0),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  /// Read from 1 back to 0.
  static final _comesBack = Tween(
    begin: Offset.zero,
    end: const Offset(-_way, 0),
  ).chain(CurveTween(curve: Curves.easeInCubic));

  @override
  Widget build(BuildContext context) {
    final motions = context.dependOnInheritedWidgetOfExactType<_Motions>();
    final coming = motions?.coming ?? kAlwaysCompleteAnimation;
    final covered = motions?.covered ?? kAlwaysDismissedAnimation;
    final direction = Directionality.of(context);
    // Moving it draws neither the bar nor what is on it again.
    return RepaintBoundary(
      child: FadeTransition(
        opacity: coming.drive(_fade),
        child: SlideTransition(
          position: coming.drive(_comes),
          textDirection: direction,
          child: SlideTransition(
            position: covered.drive(_comesBack),
            textDirection: direction,
            child: RepaintBoundary(child: child),
          ),
        ),
      ),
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
