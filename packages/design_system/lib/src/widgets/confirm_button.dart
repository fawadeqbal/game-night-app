import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/widgets/game_button.dart';

/// `confirmTap`: a button for something that can't be undone. The first tap
/// says what a second one, soon after, will do.
class ConfirmButton extends StatefulWidget {
  const ConfirmButton({
    required this.label,
    required this.confirmLabel,
    required this.onConfirmed,
    this.kind = GameButtonKind.dangerSmall,
    this.busyLabel,
    super.key,
  });

  final String label;
  final String confirmLabel;
  final VoidCallback onConfirmed;
  final GameButtonKind kind;
  final String? busyLabel;

  static const wait = Duration(seconds: 4);

  @override
  State<ConfirmButton> createState() => _ConfirmButtonState();
}

class _ConfirmButtonState extends State<ConfirmButton> {
  Timer? _armed;

  bool get _isArmed => _armed?.isActive ?? false;

  void _onPressed() {
    if (_isArmed) {
      _armed?.cancel();
      widget.onConfirmed();
    } else {
      _armed = Timer(ConfirmButton.wait, () => setState(() {}));
    }
    setState(() {});
  }

  @override
  void dispose() {
    _armed?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: _isArmed,
    child: GameButton(
      label: _isArmed ? widget.confirmLabel : widget.label,
      kind: _isArmed && widget.kind == GameButtonKind.dangerSmall
          ? GameButtonKind.dangerArmed
          : widget.kind,
      fullWidth: true,
      busyLabel: widget.busyLabel,
      onPressed: _onPressed,
    ),
  );
}
