import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/widgets/press_feel.dart';
import 'package:material_ui/material_ui.dart';

/// Tap handling shared by every button: tracks the pressed state, ignores
/// taps when disabled, and gives the semantics a screen reader needs.
///
/// It looks pressed in the very next picture after a finger comes down. A
/// [GestureDetector] in a list only says so 100 ms later, or not at all after
/// a quick tap, and a button that waits that long feels slow.
/// Each button draws its own pressed look from [builder].
class Pressable extends StatefulWidget {
  const Pressable({
    required this.onTap,
    required this.builder,
    required this.label,
    super.key,
  });

  /// Null disables the button.
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, {required bool pressed}) builder;

  /// What a screen reader says.
  final String label;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  /// The finger that is on some button. One inside another keeps the outer
  /// one still.
  static int? _taken;

  bool _pressed = false;
  Offset _downAt = Offset.zero;

  void _down(PointerDownEvent event) {
    if (widget.onTap == null || _taken == event.pointer) return;
    _taken = event.pointer;
    _downAt = event.position;
    setState(() => _pressed = true);
  }

  /// The finger scrolls.
  void _move(PointerMoveEvent event) {
    if (_pressed && (event.position - _downAt).distance > kTouchSlop) {
      setState(() => _pressed = false);
    }
  }

  /// However quick the tap, it was seen in one picture at least.
  void _release(PointerEvent _) {
    if (!_pressed) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && _pressed) setState(() => _pressed = false);
      })
      ..ensureVisualUpdate();
  }

  void _tap() {
    PressFeel.tell(context);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    label: widget.label,
    excludeSemantics: true,
    onTap: widget.onTap,
    child: Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap == null ? null : _tap,
        child: widget.builder(context, pressed: _pressed),
      ),
    ),
  );
}

/// Slides [child] down by [depth] while pressed, like the web's
/// `:active{transform:translateY(..)}`. It goes down at once and comes back
/// gently. No movement with reduced motion.
class PressShift extends StatelessWidget {
  const PressShift({
    required this.pressed,
    required this.depth,
    required this.child,
    this.duration,
    super.key,
  });

  final bool pressed;
  final double depth;
  final Duration? duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = Motion.of(context);
    return AnimatedContainer(
      duration: pressed ? Duration.zero : duration ?? motion.press,
      transform: Matrix4.translationValues(
        0,
        pressed && !motion.isReduced ? depth : 0,
        0,
      ),
      child: child,
    );
  }
}

/// The web's disabled look: `opacity:.62; filter:saturate(.55)`.
class DisabledLook extends StatelessWidget {
  const DisabledLook({required this.disabled, required this.child, super.key});

  final bool disabled;
  final Widget child;

  static const double opacity = .62;
  static const double saturation = .55;

  /// A colour matrix for CSS `saturate(s)`, and `opacity` with it: together
  /// they take a phone half of what one after the other does.
  static List<double> saturate(double s, {double opacity = 1}) => [
    .213 + .787 * s, .715 - .715 * s, .072 - .072 * s, 0, 0, //
    .213 - .213 * s, .715 + .285 * s, .072 - .072 * s, 0, 0, //
    .213 - .213 * s, .715 - .715 * s, .072 + .928 * s, 0, 0, //
    0, 0, 0, opacity, 0,
  ];

  static final _filter = ColorFilter.matrix(
    saturate(saturation, opacity: opacity),
  );

  /// The web's pressed look for plain buttons: `filter:brightness(.94)`.
  static const pressedDim = ColorFilter.matrix([
    .94, 0, 0, 0, 0, //
    0, .94, 0, 0, 0, //
    0, 0, .94, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) =>
      disabled ? ColorFiltered(colorFilter: _filter, child: child) : child;
}
