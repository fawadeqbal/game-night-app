import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';

/// A search field that asks once the typing stops, with what it found under
/// it. The one way to look for something the server knows.
class LiveSearch<T> extends StatefulWidget {
  const LiveSearch({
    required this.label,
    required this.hint,
    required this.ask,
    required this.none,
    required this.row,
    this.maxLength,
    super.key,
  });

  /// Read out.
  final String label;
  final String hint;
  final int? maxLength;
  final Future<Result<List<T>>> Function(String text) ask;

  /// Said when nothing is found for a text.
  final String Function(String text) none;
  final Widget Function(T found) row;

  static const _pause = Duration(milliseconds: 250);
  static const _least = 2;

  @override
  State<LiveSearch<T>> createState() => _LiveSearchState();
}

class _LiveSearchState<T> extends State<LiveSearch<T>> {
  final _field = TextEditingController();
  Timer? _typing;

  /// What was asked last. Answers to anything older are dropped.
  String _asked = '';
  bool _isAsking = false;

  /// Null until something was looked for.
  Result<List<T>>? _found;

  @override
  void dispose() {
    _typing?.cancel();
    _field.dispose();
    super.dispose();
  }

  String get _text => _field.text.trim();

  void _onChanged(String _) {
    _typing?.cancel();
    _typing = Timer(LiveSearch._pause, () => unawaited(_find()));
  }

  Future<void> _find({bool again = false}) async {
    _typing?.cancel();
    final text = _text;
    if (text == _asked && !again) return;
    _asked = text;
    if (text.length < LiveSearch._least) {
      return setState(() {
        _found = null;
        _isAsking = false;
      });
    }
    setState(() => _isAsking = true);
    final found = await widget.ask(text);
    if (!mounted || text != _asked) return;
    setState(() {
      _found = found;
      _isAsking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.x8,
      children: [
        GameField(
          isBare: true,
          label: widget.label,
          hint: widget.hint,
          icon: GameIcons.search,
          controller: _field,
          maxLength: widget.maxLength,
          action: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: () => unawaited(_find(again: true)),
        ),
        ...switch (_found) {
          null when _isAsking => const [LoadingArea(height: 64)],
          null => const <Widget>[],
          Err(:final failure) => [Notice(words.problem(failure))],
          Ok(value: []) => [
            SmallNote(widget.none(_asked), textAlign: TextAlign.center),
          ],
          Ok(:final value) => value.map(widget.row),
        },
      ],
    );
  }
}
