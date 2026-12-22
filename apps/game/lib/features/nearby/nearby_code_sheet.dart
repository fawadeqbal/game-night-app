import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/features/nearby/nearby_visit.dart';
import 'package:game_night/features/nearby/nearby_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for the code of [table] and sits down there. True once they are in.
Future<bool> showNearbyCodeSheet(
  BuildContext context,
  NearbyTable table,
) async =>
    await showGameSheet<bool>(context, builder: (_) => _CodeSheet(table)) ??
    false;

class _CodeSheet extends ConsumerStatefulWidget {
  const _CodeSheet(this.table);

  final NearbyTable table;

  @override
  ConsumerState<_CodeSheet> createState() => _CodeSheetState();
}

class _CodeSheetState extends ConsumerState<_CodeSheet> {
  final _code = TextEditingController();
  String? _why;
  bool _isJoining = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (_isJoining) return;
    final words = AppLocalizations.of(context);
    final host = widget.table.hostName;
    if (_code.text.length != NearbyCode.length) {
      return setState(() => _why = words.nearbyWrongCode(host));
    }
    setState(() {
      _why = null;
      _isJoining = true;
    });
    final result = await ref
        .read(nearbyVisitProvider.notifier)
        .join(widget.table, _code.text);
    if (!mounted) return;
    if (result case Ok(value: null)) return Navigator.of(context).pop(true);
    setState(() {
      _isJoining = false;
      _why = switch (result) {
        Ok(value: final why?) => words.nearbyRefusal(why, host),
        _ => words.nearbyNotReached(host),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final host = widget.table.hostName;
    return GameSheet(
      title: words.nearbyTableOf(host),
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Lead(words.nearbyCodeBody(host)),
          GameField(
            isCode: true,
            label: words.nearbyCode,
            controller: _code,
            hint: 'K7QX',
            autofocus: true,
            action: TextInputAction.go,
            capitalization: TextCapitalization.characters,
            formatters: [
              const TextInputFormatter.withFunction(_onlyLetters),
              LengthLimitingTextInputFormatter(NearbyCode.length),
            ],
            // The last letter is all it takes.
            onChanged: (text) {
              if (text.length == NearbyCode.length) unawaited(_join());
            },
            onSubmitted: () => unawaited(_join()),
          ),
          if (_why case final why?) Notice(why),
          GameButton(
            label: words.nearbySitDown,
            kind: GameButtonKind.gold,
            busyLabel: _isJoining ? words.oneMoment : null,
            onPressed: () => unawaited(_join()),
          ),
        ],
      ),
    );
  }

  static final _other = RegExp('[^A-Z0-9]');

  static TextEditingValue _onlyLetters(
    TextEditingValue before,
    TextEditingValue after,
  ) {
    final text = after.text.toUpperCase().replaceAll(_other, '');
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
