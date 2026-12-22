import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/motion.dart';
import 'package:gn_design_system/src/tokens/typography.dart';

/// `.rsc`: what someone just sent, in the middle of the `RoomStrip`: who, and
/// an emoji, a few words or a sticker.
class TalkPop extends StatelessWidget {
  const TalkPop({
    required this.name,
    this.text,
    this.emoji,
    this.art,
    this.avatar,
    this.isMine = false,
    super.key,
  });

  /// Null for someone watching.
  final Widget? avatar;
  final String name;

  /// One of these.
  final String? text;
  final String? emoji;
  final Widget? art;
  final bool isMine;

  static const double height = 28;
  static const double avatarSize = 24;
  static const _fill = Color(0x29FFFFFF);
  static const double _nameWidth = 70;

  @override
  Widget build(BuildContext context) {
    final ink = isMine ? GameColors.goldInk : GameColors.onFelt;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Semantics(
        liveRegion: true,
        child: Container(
          height: height,
          padding: EdgeInsetsDirectional.only(
            start: avatar == null ? 8 : 2,
            end: 9,
          ),
          decoration: BoxDecoration(
            color: isMine ? GameColors.gold : _fill,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              ?avatar,
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _nameWidth),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GameType.body(
                    FontSizes.caption,
                    weight: GameFonts.black,
                  ).copyWith(color: ink),
                ),
              ),
              if (emoji case final emoji?)
                Text(
                  emoji,
                  style: GameType.body(FontSizes.button).copyWith(height: 1.1),
                ),
              if (text case final text?)
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GameType.body(
                      FontSizes.label,
                      weight: GameFonts.extraBold,
                    ).copyWith(color: ink),
                  ),
                ),
              if (art case final art?)
                Flexible(
                  child: FittedBox(fit: BoxFit.scaleDown, child: art),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lets [child] slide in, and lets it go when [isLeaving].
class TalkPopMotion extends StatefulWidget {
  const TalkPopMotion({required this.child, this.isLeaving = false, super.key});

  final Widget child;
  final bool isLeaving;

  @override
  State<TalkPopMotion> createState() => _TalkPopMotionState();
}

class _TalkPopMotionState extends State<TalkPopMotion>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _time.duration = Motion.of(context).fade;
    if (!widget.isLeaving) unawaited(_time.forward());
  }

  @override
  void didUpdateWidget(TalkPopMotion old) {
    super.didUpdateWidget(old);
    if (widget.isLeaving && !old.isLeaving) unawaited(_time.reverse());
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _time,
    child: AnimatedBuilder(
      animation: _time,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, (widget.isLeaving ? -6 : 6) * (1 - _time.value)),
        child: child,
      ),
    ),
  );
}
