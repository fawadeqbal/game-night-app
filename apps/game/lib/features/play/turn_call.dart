import 'package:flutter/widgets.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// Calls out every new turn across the board. The first one of a game too,
/// but not the one that was on when the board opened.
class TurnCall extends StatefulWidget {
  const TurnCall({
    required this.turn,
    required this.title,
    required this.detail,
    this.isMine = false,
    this.isFirst = false,
    super.key,
  });

  /// Which turn it is. Null when it is nobody's.
  final Object? turn;
  final String title;
  final String detail;
  final bool isMine;

  /// Nobody has played yet.
  final bool isFirst;

  @override
  State<TurnCall> createState() => _TurnCallState();
}

class _TurnCallState extends State<TurnCall> {
  late int _calls = widget.isFirst ? 1 : 0;

  @override
  void didUpdateWidget(TurnCall old) {
    super.didUpdateWidget(old);
    if (widget.turn != old.turn && widget.turn != null) _calls++;
  }

  @override
  Widget build(BuildContext context) => _calls == 0 || widget.turn == null
      ? const SizedBox.shrink()
      : Center(
          child: TurnBanner(
            id: _calls,
            isMine: widget.isMine,
            turn: TurnTint.of(context),
            title: widget.title,
            detail: widget.detail,
          ),
        );
}
