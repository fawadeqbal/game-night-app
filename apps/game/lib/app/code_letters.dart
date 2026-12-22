import 'package:flutter/services.dart';
import 'package:gn_domain/gn_domain.dart';

/// Keeps a code to its letters, and leaves a pasted link as it is.
class CodeLetters extends TextInputFormatter {
  const CodeLetters();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.contains('/') || text.contains(':')) return newValue;
    final code = JoinCode.of(text);
    if (code == text && code.length <= JoinCode.length) return newValue;
    final kept = code.length > JoinCode.length
        ? code.substring(0, JoinCode.length)
        : code;
    return TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(offset: kept.length),
    );
  }
}
