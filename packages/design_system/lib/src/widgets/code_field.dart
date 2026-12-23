import 'package:flutter/services.dart';
import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/tokens/radii.dart';
import 'package:gn_design_system/src/tokens/spacing.dart';
import 'package:gn_design_system/src/tokens/typography.dart';
import 'package:material_ui/material_ui.dart';

const _clear = Color(0x00000000);

/// The digits of an emailed code, each in a box of its own. Under the boxes is
/// one field, so what the keyboard offers and a paste both fill it at once.
class CodeField extends StatefulWidget {
  const CodeField({
    required this.label,
    required this.controller,
    required this.onComplete,
    required this.focusNode,
    this.length = 6,
    this.enabled = true,
    super.key,
  });

  /// Read out by screen readers.
  final String label;
  final TextEditingController controller;

  /// A whole code is there: typed, pasted or put in by the keyboard.
  final VoidCallback onComplete;
  final int length;
  final FocusNode focusNode;
  final bool enabled;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<CodeField> {
  static const double _height = 52;

  int _last = 0;

  void _changed(String code) {
    final isAtOnce = code.length - _last >= CodeDigits.shortest;
    _last = code.length;
    if (code.length == widget.length || isAtOnce) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.x12),
    child: SizedBox(
      height: _height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: ListenableBuilder(
              listenable: Listenable.merge([
                widget.controller,
                widget.focusNode,
              ]),
              builder: (context, _) => _boxes(context, widget.controller.text),
            ),
          ),
          Semantics(
            label: widget.label,
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              autofocus: true,
              readOnly: !widget.enabled,
              expands: true,
              maxLines: null,
              showCursor: false,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.go,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: const [CodeDigits()],
              onChanged: _changed,
              onSubmitted: (_) => widget.onComplete(),
              // The boxes show the digits.
              style: GameType.body(FontSizes.base).copyWith(color: _clear),
              decoration: const InputDecoration(
                filled: false,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _boxes(BuildContext context, String code) {
    final c = GameColors.of(context);
    final next = widget.focusNode.hasFocus ? code.length : -1;
    // A server may send more digits than usual.
    final count = code.length > widget.length ? code.length : widget.length;
    return Row(
      textDirection: TextDirection.ltr,
      spacing: Space.x8,
      children: [
        for (var at = 0; at < count; at++)
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: at == next ? c.accent.withValues(alpha: .12) : null,
                borderRadius: BorderRadius.circular(Radii.input),
                border: Border.all(
                  color: at == next ? c.accent : c.line,
                  width: 2,
                ),
              ),
              child: Center(
                child: at < code.length
                    ? Text(
                        code[at],
                        textScaler: TextScaler.noScaling,
                        style: GameType.display(
                          FontSizes.h1L,
                          letterSpacing: 0,
                        ).copyWith(color: c.ink),
                      )
                    : at == next
                    ? Container(width: 2, height: 26, color: c.accent)
                    : null,
              ),
            ),
          ),
      ],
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
