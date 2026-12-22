import 'package:flutter/services.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:gn_design_system/src/widgets/pressable.dart';
import 'package:material_ui/material_ui.dart';

const _hint = Color(0xFF757575);
const _clear = Color(0x00000000);

/// `label.f` with its `.in`: a line of text with its name above.
class GameField extends StatelessWidget {
  const GameField({
    required this.label,
    required this.controller,
    this.focusNode,
    this.hint,
    this.autofocus = false,
    this.enabled = true,
    this.maxLength,
    this.keyboard,
    this.action,
    this.autofill = const [],
    this.capitalization = TextCapitalization.none,
    this.onSubmitted,
    this.formatters = const [],
    this.isCode = false,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? hint;
  final List<TextInputFormatter> formatters;

  /// `.codein`: a code friends share, in big letters without a label above.
  final bool isCode;
  final bool autofocus;
  final bool enabled;
  final int? maxLength;
  final TextInputType? keyboard;
  final TextInputAction? action;
  final Iterable<String> autofill;
  final TextCapitalization capitalization;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final isPlain = isCode || keyboard == TextInputType.emailAddress;
    final style = isCode
        ? GameType.display(FontSizes.h1L, letterSpacing: .2)
        : GameType.body(FontSizes.base, weight: GameFonts.bold);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.x14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x6,
        children: [
          if (!isCode)
            ExcludeSemantics(
              child: Text(
                label,
                style: GameType.body(
                  FontSizes.bodyL,
                  weight: GameFonts.extraBold,
                ).copyWith(color: c.ink),
              ),
            ),
          Semantics(
            label: label,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              enabled: enabled,
              keyboardType: keyboard,
              textInputAction: action,
              autofillHints: autofill,
              textCapitalization: capitalization,
              autocorrect: !isPlain,
              enableSuggestions: !isPlain,
              textAlign: isCode ? TextAlign.center : TextAlign.start,
              inputFormatters: [
                ...formatters,
                if (maxLength != null)
                  LengthLimitingTextInputFormatter(maxLength),
              ],
              onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
              cursorColor: c.accent,
              style: style.copyWith(color: c.ink),
              decoration: _box(
                c,
                hint: hint,
                hintStyle: style.copyWith(color: isCode ? c.line : _hint),
                padding: (HitTarget.input - FontSizes.base * 1.5) / 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _box(
  GameColors c, {
  required TextStyle hintStyle,
  required double padding,
  String? hint,
}) {
  OutlineInputBorder edge(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.input),
    borderSide: BorderSide(color: color, width: 2),
  );
  return InputDecoration(
    isDense: true,
    contentPadding: EdgeInsets.symmetric(
      horizontal: Space.x14,
      vertical: padding,
    ),
    hintText: hint,
    hintStyle: hintStyle,
    filled: false,
    fillColor: _clear,
    enabledBorder: edge(c.line),
    disabledBorder: edge(c.line),
    focusedBorder: edge(c.accent),
  );
}

/// `.in.code`: the digits of an emailed code. One field, so what the keyboard
/// offers and a paste both fill it at once.
class CodeField extends StatefulWidget {
  const CodeField({
    required this.label,
    required this.controller,
    required this.onComplete,
    this.length = 6,
    this.focusNode,
    this.enabled = true,
    super.key,
  });

  /// Read out by screen readers.
  final String label;
  final TextEditingController controller;

  /// A whole code is there: typed, pasted or put in by the keyboard.
  final VoidCallback onComplete;
  final int length;
  final FocusNode? focusNode;
  final bool enabled;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<CodeField> {
  int _last = 0;

  void _changed(String code) {
    final isAtOnce = code.length - _last >= CodeDigits.shortest;
    _last = code.length;
    if (code.length == widget.length || isAtOnce) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final style = GameType.body(FontSizes.h1L, weight: GameFonts.black)
        .copyWith(
          letterSpacing: FontSizes.h1L * .42,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    return Padding(
      padding: const EdgeInsets.only(top: Space.x2, bottom: Space.x14),
      child: Semantics(
        label: widget.label,
        child: ValueListenableBuilder(
          valueListenable: widget.controller,
          // A caret between the dots only gets in their way.
          builder: (context, typed, _) => TextField(
            showCursor: typed.text.isNotEmpty,
            controller: widget.controller,
            focusNode: widget.focusNode,
            autofocus: true,
            readOnly: !widget.enabled,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.go,
            textAlign: TextAlign.center,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: const [CodeDigits()],
            onChanged: _changed,
            onSubmitted: (_) => widget.onComplete(),
            cursorColor: c.accent,
            style: style.copyWith(color: c.ink),
            decoration: _box(
              c,
              hint: '•' * widget.length,
              hintStyle: style.copyWith(color: c.line),
              padding: Space.x12,
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps the digits of what was typed. From a whole message it takes the code.
class CodeDigits extends TextInputFormatter {
  const CodeDigits();

  static const shortest = 6;
  static const longest = 10;
  static final _code = RegExp(r'\b\d{6,10}\b');

  static String of(String text) {
    final whole = _code.firstMatch(text)?[0];
    if (whole != null) return whole;
    final digits = text.replaceAll(RegExp(r'\D'), '');
    return digits.length > longest ? digits.substring(0, longest) : digits;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = of(newValue.text);
    return digits == newValue.text
        ? newValue
        : TextEditingValue(
            text: digits,
            selection: TextSelection.collapsed(offset: digits.length),
          );
  }
}

/// `.err` and `.ok`: how something in a form went. Read out at once.
class Notice extends StatelessWidget {
  const Notice(this.text, {this.isError = true, super.key});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: Space.x14),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.x14,
          vertical: Space.x10,
        ),
        decoration: BoxDecoration(
          color: isError
              ? c.bad.withValues(alpha: .12)
              : c.accent.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(Radii.chip),
        ),
        child: Text(
          text,
          style: GameType.body(
            FontSizes.base,
            weight: GameFonts.bold,
          ).copyWith(color: isError ? c.bad : c.accentText),
        ),
      ),
    );
  }
}

/// `.orl`: a word between two lines.
class OrLine extends StatelessWidget {
  const OrLine(this.word, {super.key});

  final String word;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    final line = Expanded(child: Container(height: 1, color: c.line));
    return Padding(
      padding: const EdgeInsets.only(top: Space.x14, bottom: Space.x10),
      child: Row(
        spacing: Space.x10,
        children: [
          line,
          Text(
            word,
            style: GameType.body(
              FontSizes.label,
              weight: GameFonts.extraBold,
            ).copyWith(color: c.muted),
          ),
          line,
        ],
      ),
    );
  }
}

/// `.link`: a quiet button that looks like a link.
class LinkButton extends StatelessWidget {
  const LinkButton(
    this.label, {
    required this.onPressed,
    this.isSmall = false,
    super.key,
  });

  /// A plain link in a line of small text (`.small a`).
  final bool isSmall;

  final String label;

  /// Null while it can't be used.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = GameColors.of(context);
    return Pressable(
      label: label,
      onTap: onPressed,
      builder: (context, {required pressed}) => Opacity(
        opacity: onPressed == null || pressed ? .7 : 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: HitTarget.button),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isSmall ? 0 : Space.x4,
              vertical: Space.x6,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                style:
                    GameType.body(
                      isSmall ? FontSizes.body : FontSizes.base,
                      weight: isSmall ? GameFonts.medium : GameFonts.extraBold,
                    ).copyWith(
                      color: isSmall ? c.ink : c.muted,
                      decoration: onPressed == null
                          ? null
                          : TextDecoration.underline,
                      decorationColor: isSmall ? c.ink : c.muted,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.small.muted`: a quiet line under something.
class SmallNote extends StatelessWidget {
  const SmallNote(this.text, {this.textAlign, super.key});

  final String text;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: textAlign,
    style: GameType.body(FontSizes.body)
        .copyWith(color: GameColors.of(context).muted),
  );
}
