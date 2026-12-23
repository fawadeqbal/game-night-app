import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/features/auth/waiting_code.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Typing the emailed code, for signing in and for saving a guest. It checks
/// itself when the code is whole.
class CodeForm extends ConsumerStatefulWidget {
  const CodeForm({
    required this.email,
    required this.use,
    required this.verify,
    required this.resend,
    super.key,
  });

  final String email;
  final CodeUse use;
  final Future<Result<Account>> Function(String code) verify;
  final Future<Result<Object?>> Function() resend;

  @override
  ConsumerState<CodeForm> createState() => _CodeFormState();
}

class _CodeFormState extends ConsumerState<CodeForm> with Submitting<CodeForm> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  bool _isNewSent = false;
  bool _isResending = false;

  WaitingCodeNotifier get _waiting => ref.read(waitingCodeProvider.notifier);

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final code = CodeDigits.of(_code.text);
    if (!EmailAddress.isCode(code)) {
      showProblem(AppLocalizations.of(context).enterCode);
      _focus.requestFocus();
      return;
    }
    // The screen is gone as soon as the code is right.
    final waiting = _waiting;
    _isNewSent = false;
    if (await submit(() => widget.verify(code))) return waiting.clear();
    if (!mounted) return;
    _code.clear();
    _focus.requestFocus();
  }

  Future<void> _paste() async {
    final words = AppLocalizations.of(context);
    final copied = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final code = CodeDigits.of(copied?.text ?? '');
    if (!EmailAddress.isCode(code)) return showProblem(words.copyCodeFirst);
    _code.text = code;
    await _check();
  }

  Future<void> _sendNew() async {
    _isResending = true;
    final isSent = await submit(widget.resend);
    if (!mounted) return;
    setState(() {
      _isResending = false;
      _isNewSent = isSent;
    });
    if (!isSent) return;
    _waiting.sent(widget.use, widget.email);
    _code.clear();
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final isChecking = isBusy && !_isResending;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SignInHeading(
          title: words.checkEmail,
          body: words.codeSentTo(widget.email),
          strong: widget.email,
          action: LinkButton(
            words.changeEmail,
            onPressed: isBusy ? null : _waiting.clear,
          ),
        ),
        if (problem case final problem?)
          Notice(problem)
        else if (_isNewSent)
          Notice(words.newCodeSent, isError: false),
        CodeField(
          label: words.codeLabel,
          controller: _code,
          focusNode: _focus,
          enabled: !isBusy,
          onComplete: _check,
        ),
        GameButton(
          label: words.continueLabel,
          kind: GameButtonKind.gold,
          busyLabel: isChecking ? words.checking : null,
          onPressed: _check,
        ),
        // The gold button's edge comes under it.
        const SizedBox(height: Space.x14),
        ButtonPair(
          GameButton(
            label: words.pasteCode,
            kind: GameButtonKind.secondary,
            icon: const GameIcon(SignInIcons.paste),
            iconSize: 20,
            isTight: true,
            fullWidth: true,
            onPressed: isBusy ? null : _paste,
          ),
          Center(
            child: _NewCodeButton(
              isSending: _isResending && isBusy,
              onPressed: isBusy ? null : _sendNew,
            ),
          ),
        ),
        const SizedBox(height: Space.x8),
        SmallNote(words.noEmail, textAlign: TextAlign.center),
      ],
    );
  }
}

/// Counts down to when the mail server sends another, instead of failing.
class _NewCodeButton extends ConsumerStatefulWidget {
  const _NewCodeButton({required this.isSending, required this.onPressed});

  final bool isSending;
  final VoidCallback? onPressed;

  @override
  ConsumerState<_NewCodeButton> createState() => _NewCodeButtonState();
}

class _NewCodeButtonState extends ConsumerState<_NewCodeButton> {
  Timer? _ticking;

  @override
  void dispose() {
    _ticking?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final colors = GameColors.of(context);
    final now = ref.watch(servicesProvider).clock.now();
    final left = ref.watch(waitingCodeProvider)?.left(now) ?? Duration.zero;
    _ticking?.cancel();
    if (left > Duration.zero) {
      _ticking = Timer(const Duration(seconds: 1), () => setState(() {}));
    }
    final seconds = (left.inMilliseconds / 1000).ceil();
    return LinkButton(
      widget.isSending
          ? words.sending
          : seconds > 0
          ? words.newCodeIn(seconds)
          : words.sendNewCode,
      leading: seconds > 0 && !widget.isSending
          ? CountdownRing(
              Countdown(left: left, whole: WaitingCode.pause),
              size: 20,
              color: colors.accent,
              track: colors.line,
            )
          : null,
      onPressed: seconds > 0 ? null : widget.onPressed,
    );
  }
}
