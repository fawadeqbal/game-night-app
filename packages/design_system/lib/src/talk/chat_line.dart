import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

/// `.chatl li`: one message in a chat. Yours are on the other side. The first
/// of a run by the same person has their [name] and [avatar].
class ChatLine extends StatelessWidget {
  const ChatLine({
    this.text,
    this.emoji,
    this.art,
    this.name,
    this.avatar,
    this.isMine = false,
    this.isSending = false,
    this.onTap,
    this.tapLabel,
    super.key,
  });

  /// One of these.
  final String? text;
  final String? emoji;
  final Widget? art;

  /// Null when the message above is by the same person.
  final String? name;
  final Widget? avatar;
  final bool isMine;

  /// On its way: a little lighter until the server has it.
  final bool isSending;

  /// What can be done about whoever wrote it. [tapLabel] says so to a screen
  /// reader.
  final VoidCallback? onTap;
  final String? tapLabel;

  static const double avatarSize = 26;
  static const _round = Radius.circular(16);
  static const _tail = Radius.circular(4);

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final text = this.text;
    final isFirst = name != null;
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: isMine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (name case final name?)
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GameType.body(
              FontSizes.caption,
              weight: GameFonts.black,
            ).copyWith(color: c.muted, height: 1.2),
          ),
        if (text != null)
          Text(
            text,
            style: GameType.body(
              FontSizes.bodyL,
              weight: GameFonts.bold,
            ).copyWith(color: c.ink),
          ),
        if (emoji case final emoji?)
          Text(
            emoji,
            style: GameType.body(FontSizes.h1L).copyWith(height: 1.2),
          ),
        if (art case final art?)
          Padding(padding: const EdgeInsets.all(3), child: art),
      ],
    );
    final line = Padding(
      padding: EdgeInsets.only(top: isFirst ? Space.x4 : 0),
      child: Align(
        alignment: isMine
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: .88,
          alignment: isMine
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Row(
            mainAxisAlignment: isMine
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: Space.x8,
            children: [
              if (!isMine) SizedBox(width: avatarSize, child: avatar),
              Flexible(
                child: AnimatedOpacity(
                  opacity: isSending ? .6 : 1,
                  duration: const Duration(milliseconds: 120),
                  child: text == null
                      ? body
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            color: isMine
                                ? mixOklab(c.accent, c.card, .22)
                                : c.card,
                            borderRadius: BorderRadiusDirectional.only(
                              topStart: _round,
                              topEnd: isMine && !isFirst ? _tail : _round,
                              bottomStart: isMine ? _round : _tail,
                              bottomEnd: isMine ? _tail : _round,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 5,
                            ),
                            child: body,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (onTap == null) return line;
    return Semantics(
      onTapHint: tapLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: line,
      ),
    );
  }
}
